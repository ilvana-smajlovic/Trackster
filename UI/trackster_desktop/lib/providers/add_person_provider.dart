import 'package:trackster_desktop/models/media.dart';
import 'package:trackster_desktop/models/gender.dart';
import 'package:trackster_desktop/models/person.dart';
import 'package:trackster_desktop/providers/admin_api.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/paged_listing.dart';

export 'package:trackster_desktop/providers/admin_api.dart'
    show CrewRole, PickedImage;

class Credit {
  final Media media;
  CrewRole role;
  String characterName;

  Credit(this.media, this.role, [this.characterName = ""]);
}

// A saved person-on-media link, so editing can tell what changed
class _CreditLink {
  final int id;
  final int mediaId;
  final int? crewRoleId;
  final String characterName;

  _CreditLink(this.id, this.mediaId, this.crewRoleId, this.characterName);
}

class PersonDraft {
  int? personId;
  String? existingPicture;
  final List<_CreditLink> _creditLinks = [];

  bool get isEditing => personId != null;

  String name = "";
  String lastName = "";
  DateTime? birthday;
  int? genderId;
  String biography = "";
  PickedImage? photo;
  List<Credit> credits = [];
}

class AddPersonProvider extends BaseProvider<Person>
    with AdminApi<Person>, PagedListing<Person> {
  AddPersonProvider() : super("Person");

  List<Media> media = [];
  List<CrewRole> crewRoles = [];
  List<Gender> genders = [];

  bool isLoadingOptions = false;
  String? optionsError;
  bool optionsLoaded = false;

  // Why a new person can't be added yet (a list the form needs is empty), or null when they can
  String? get cantAddReason => optionsLoaded && genders.isEmpty
      ? "Add a gender in Reference data first: every person needs one."
      : null;

  int deletedCount = 0;

  @override
  Person fromJson(data) => Person.fromJson(data);

  // The People section: deleted people too, so they can be restored
  @override
  Future<PageOf<Person>> fetchPage(int page, String query) async {
    final search = Uri.encodeQueryComponent(query);
    final results = await Future.wait([
      getPage(
        "Person/GetList?include_deleted=true&search=$search",
        Person.fromJson,
        page: page,
      ),
      getPage(
        "Person/GetList?search=$search",
        Person.fromJson,
        page: 0,
        pageSize: 1,
      ),
    ]);
    deletedCount = results[0].total - results[1].total;
    return results[0];
  }

  @override
  bool isSame(Person a, Person b) => a.person_id == b.person_id;

  Future<void> loadOptions() async {
    isLoadingOptions = true;
    optionsError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        getList("Media/GetList", Media.fromJson),
        getList("CrewRole/GetList", CrewRole.fromJson),
        getList("Gender/GetList", Gender.fromJson),
      ]);
      media = results[0] as List<Media>;
      crewRoles = results[1] as List<CrewRole>;
      genders = results[2] as List<Gender>;
      optionsLoaded = true;
    } catch (e) {
      optionsError = "Couldn't load media, roles and genders: $e";
    } finally {
      isLoadingOptions = false;
      notifyListeners();
    }
  }

  static String fullName(Person p) =>
      "${p.name ?? ''} ${p.last_name ?? ''}".trim();

  Future<void> deletePerson(Person person) async {
    await send("DELETE", "Person/Delete?id=${person.person_id}");
    person.is_deleted = true;
    notifyListeners();
  }

  Future<void> restorePerson(Person person) async {
    await send("PUT", "Person/Restore/${person.person_id}");
    person.is_deleted = false;
    notifyListeners();
  }

  Future<void> purgePerson(Person person) async {
    await send("DELETE", "Person/Purge/${person.person_id}");
    if (pinned != null && isSame(pinned!, person)) pinned = null;
    await reload();
  }

  CrewRole? crewRoleNamed(String name) {
    for (final role in crewRoles) {
      if (role.name.toLowerCase() == name.toLowerCase()) return role;
    }
    return null;
  }

  List<Media> searchMedia(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return media
        .where((m) => (m.title ?? "").toLowerCase().contains(q))
        .take(8)
        .toList();
  }

  // Fills a draft with what's saved for [person], so the form can edit them
  Future<PersonDraft> loadDraft(Person person) async {
    final id = person.person_id!;
    final draft = PersonDraft()
      ..personId = id
      ..name = person.name ?? ""
      ..lastName = person.last_name ?? ""
      ..birthday = person.birthday
      ..genderId = person.gender_id
      ..biography = person.biography ?? ""
      ..existingPicture = (person.picture?.isEmpty ?? true)
          ? null
          : person.picture;

    final links = await getAllJson("MediaPersonRole/GetList?person_id=$id");
    for (final link in links) {
      final creditLink = _CreditLink(
        link['mediapersonrole_id'] as int,
        link['media_id'] as int,
        link['crew_role_id'] as int?,
        (link['character_name'] as String?) ?? "",
      );
      draft._creditLinks.add(creditLink);

      final title = _find(media, (m) => m.media_id == creditLink.mediaId);
      final role = _find(crewRoles, (r) => r.id == creditLink.crewRoleId);
      if (title != null && role != null) {
        draft.credits.add(Credit(title, role, creditLink.characterName));
      }
    }
    return draft;
  }

  static T? _find<T>(List<T> items, bool Function(T) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }

  Map<String, dynamic> _personBody(PersonDraft draft, String? picture) => {
    'name': draft.name,
    'last_name': draft.lastName,
    'birthday': draft.birthday!.toIso8601String(),
    'biography': draft.biography,
    'picture': picture,
    'gender_id': draft.genderId,
  };

  Future<Person> createPerson(PersonDraft draft) async {
    final photo = draft.photo == null ? null : await uploadImage(draft.photo!);

    final person = fromJson(
      await postJson("Person/Insert", _personBody(draft, photo)),
    );

    // The person exists from here on, so a failure below leaves them partly set up
    try {
      for (final credit in draft.credits) {
        await linkPersonToMedia(
          mediaId: credit.media.media_id!,
          personId: person.person_id!,
          role: credit.role,
          characterName: credit.characterName,
        );
      }
    } on ApiException catch (e) {
      throw ApiException(
        "${draft.name} ${draft.lastName} was saved, but not all of their "
        "credits were: ${e.message}",
      );
    }

    return person;
  }

  Future<Person> updatePerson(PersonDraft draft) async {
    final id = draft.personId!;
    final picture = draft.photo == null
        ? draft.existingPicture
        : await uploadImage(draft.photo!);

    final person = fromJson(
      await putJson("Person/Update/$id", {
        'person_id': id,
        ..._personBody(draft, picture),
      }),
    );

    try {
      // A credit with the same media and role keeps its link, with only the character name updated
      final unmatched = [...draft._creditLinks];
      for (final credit in draft.credits) {
        final index = unmatched.indexWhere(
          (l) =>
              l.mediaId == credit.media.media_id &&
              l.crewRoleId == credit.role.id,
        );
        if (index == -1) {
          await linkPersonToMedia(
            mediaId: credit.media.media_id!,
            personId: id,
            role: credit.role,
            characterName: credit.characterName,
          );
          continue;
        }

        final link = unmatched.removeAt(index);
        final characterName = credit.role.isActor
            ? credit.characterName.trim()
            : "";
        if (link.characterName != characterName) {
          await putJson("MediaPersonRole/Update/${link.id}", {
            'mediapersonrole_id': link.id,
            'media_id': link.mediaId,
            'person_id': id,
            'crew_role_id': credit.role.id,
            'character_name': characterName.isEmpty ? null : characterName,
          });
        }
      }
      for (final link in unmatched) {
        await send("DELETE", "MediaPersonRole/Delete?id=${link.id}");
      }
    } on ApiException catch (e) {
      throw ApiException(
        "${draft.name} ${draft.lastName} was saved, but not all of their "
        "credits were: ${e.message}",
      );
    }

    return person;
  }
}
