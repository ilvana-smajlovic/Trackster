import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:trackster_desktop/models/genre.dart';
import 'package:trackster_desktop/models/language.dart';
import 'package:trackster_desktop/models/media.dart';
import 'package:trackster_desktop/models/media_status.dart';
import 'package:trackster_desktop/models/person.dart';
import 'package:trackster_desktop/models/streaming_service.dart';
import 'package:trackster_desktop/providers/admin_api.dart';
import 'package:trackster_desktop/providers/base_provider.dart';

export 'package:trackster_desktop/providers/admin_api.dart'
    show CrewRole, PickedImage;

enum MediaType { movie, tvShow }

class CastMember {
  final Person person;
  CrewRole role;
  String characterName;

  CastMember(this.person, this.role, [this.characterName = ""]);
}

// A person already linked to the media being edited
class _PersonLink {
  final int id;
  final int personId;
  final int? crewRoleId;
  final String characterName;

  _PersonLink(this.id, this.personId, this.crewRoleId, this.characterName);
}

class MediaDraft {
  int? mediaId;
  int? typeRowId; // movie_id or tvshow_id
  String? existingPoster;
  String? existingBackdrop;
  final Map<int, int> _genreLinks = {}; // genre_id -> genremedia_id
  final List<_PersonLink> _personLinks = [];

  bool get isEditing => mediaId != null;

  String title = "";
  String description = "";
  DateTime? releaseDate;
  // A MediaStatuses row; null until picked (new titles start on Released)
  int? statusId;
  double rating = 0;
  String trailerUrl = "";
  PickedImage? poster;
  PickedImage? backdrop;
  Language? language;
  StreamingService? streamingService;
  MediaType? type;
  int? runtime;
  int? seasonCount;
  int? episodeCount;
  int? episodeRuntime;
  List<Genre> genres = [];
  List<CastMember> castAndCrew = [];
  List<String> tags = [];
}

// The API saves tags this way, so the form shows them the same
String normalizeTag(String tag) => tag
    .trim()
    .toLowerCase()
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .join(' ');

const maxTagLength = 40;
const maxTagsPerMedia = 20;

class AddMediaProvider extends BaseProvider<Media> with AdminApi<Media> {
  AddMediaProvider() : super("Media");

  List<Genre> genres = [];
  List<Language> languages = [];
  List<StreamingService> streamingServices = [];
  List<MediaStatus> statuses = [];
  List<CrewRole> crewRoles = [];
  List<Person> people = [];
  // Tags already used on other titles, most used first, suggested while typing
  List<String> allTags = [];

  bool isLoadingOptions = false;
  String? optionsError;
  bool optionsLoaded = false;

  // Why a new title can't be added yet (a list the form needs is empty), or null when it can
  String? get cantAddReason {
    if (!optionsLoaded) return null;
    final missing = [
      if (statuses.isEmpty) "title status",
      if (languages.isEmpty) "language",
      if (streamingServices.isEmpty) "streaming service",
    ];
    if (missing.isEmpty) return null;
    final list = missing.length == 1
        ? missing.first
        : "${missing.sublist(0, missing.length - 1).join(', ')} and ${missing.last}";
    return "Add a $list in Reference data first: every title needs one.";
  }

  @override
  Media fromJson(data) => Media.fromJson(data);

  Future<void> loadOptions() async {
    isLoadingOptions = true;
    optionsError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        getList("Genre/GetList", Genre.fromJson),
        getList("Language/GetList", Language.fromJson),
        getList("StreamingService/GetList", StreamingService.fromJson),
        getList("CrewRole/GetList", CrewRole.fromJson),
        getList("Person/GetList", Person.fromJson),
        getList("MediaStatus/GetList", MediaStatus.fromJson),
      ]);
      genres = results[0] as List<Genre>;
      languages = results[1] as List<Language>;
      streamingServices = results[2] as List<StreamingService>;
      crewRoles = results[3] as List<CrewRole>;
      people = results[4] as List<Person>;
      statuses = results[5] as List<MediaStatus>;
      optionsLoaded = true;
    } catch (e) {
      optionsError = "Couldn't load genres, languages, statuses and people: $e";
    } finally {
      isLoadingOptions = false;
      notifyListeners();
    }

    // Only suggestions, so the form works without them
    try {
      allTags = (await getAllJson("Media/AllTags")).cast<String>();
      notifyListeners();
    } catch (_) {
      // Only suggestions: without them the tag field still works
    }
  }

  // Used tags starting with (or else containing) the text, minus [exclude]
  List<String> suggestTags(String query, Iterable<String> exclude) {
    final q = normalizeTag(query);
    if (q.isEmpty) return [];
    final available = allTags.where((t) => !exclude.contains(t));
    return [
      ...available.where((t) => t.startsWith(q)),
      ...available.where((t) => !t.startsWith(q) && t.contains(q)),
    ].take(8).toList();
  }

  Future<void> _saveTags(int mediaId, List<String> tags) async {
    final response = await http.put(
      Uri.parse("${baseUrl}Media/SetTags/$mediaId"),
      headers: createHeaders(),
      body: jsonEncode({'tags': tags}),
    );
    checkResponse(response);
  }

  // What the title's state allows next (the API's state machine): Activate, Hide or Edit
  Future<List<String>> allowedActions(int mediaId) async =>
      ((await send("GET", "Media/AllowedActions/$mediaId")) as List)
          .cast<String>();

  Future<Media> changeState(int mediaId, String action) async =>
      fromJson(await send("PUT", "Media/$action/$mediaId"));

  Future<void> deleteMedia(Media media) async {
    await send("DELETE", "Media/Delete?id=${media.media_id}");
    media.is_deleted = true;
  }

  Future<void> restoreMedia(Media media) async {
    await send("PUT", "Media/Restore/${media.media_id}");
    media.is_deleted = false;
  }

  Future<void> purgeMedia(Media media) async {
    await send("DELETE", "Media/Purge/${media.media_id}");
  }

  CrewRole? crewRoleNamed(String name) {
    for (final role in crewRoles) {
      if (role.name.toLowerCase() == name.toLowerCase()) return role;
    }
    return null;
  }

  // People whose first or last name, or full name, contains the query
  List<Person> searchPeople(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return people
        .where(
          (p) =>
              "${p.name ?? ''} ${p.last_name ?? ''}".toLowerCase().contains(q),
        )
        .take(8)
        .toList();
  }

  static T? _find<T>(Iterable<T> items, bool Function(T) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }

  // Fills a draft with what's saved for [media], so the form can edit it
  Future<MediaDraft> loadDraft(Media media) async {
    final id = media.media_id!;
    final draft = MediaDraft()
      ..mediaId = id
      ..title = media.title ?? ""
      ..description = media.description ?? ""
      ..releaseDate = media.release_date
      ..rating = media.rating ?? 0
      ..trailerUrl = media.trailerUrl ?? ""
      ..existingPoster = (media.picture?.isEmpty ?? true) ? null : media.picture
      ..existingBackdrop = (media.backdrop?.isEmpty ?? true)
          ? null
          : media.backdrop;
    draft.statusId = media.media_status_id;

    final languageId = media.language_id ?? media.language?.language_id;
    final serviceId =
        media.streaming_service_id ??
        media.streaming_service?.streaming_service_id;
    draft.language = _find(languages, (l) => l.language_id == languageId);
    draft.streamingService = _find(
      streamingServices,
      (s) => s.streaming_service_id == serviceId,
    );

    final results = await Future.wait<List<dynamic>>([
      getAllJson("GenreMedia/GetList?media_id=$id"),
      getAllJson("MediaPersonRole/GetList?media_id=$id"),
      getAllJson("Movie/GetList?media_id=$id"),
      getAllJson("TVShow/GetList?media_id=$id"),
      // At most 20, so a plain list
      send("GET", "Media/Tags/$id").then((tags) => tags as List),
    ]);

    draft.tags = results[4].cast<String>().toList();

    for (final link in results[0]) {
      final genre = _find(genres, (g) => g.genre_id == link['genre_id']);
      if (genre != null && !draft.genres.contains(genre)) {
        draft.genres.add(genre);
        draft._genreLinks[genre.genre_id!] = link['genremedia_id'] as int;
      }
    }

    for (final link in results[1]) {
      final personLink = _PersonLink(
        link['mediapersonrole_id'] as int,
        link['person_id'] as int,
        link['crew_role_id'] as int?,
        (link['character_name'] as String?) ?? "",
      );
      draft._personLinks.add(personLink);

      final person = _find(people, (p) => p.person_id == personLink.personId);
      final role = _find(crewRoles, (r) => r.id == personLink.crewRoleId);
      if (person != null && role != null) {
        draft.castAndCrew.add(
          CastMember(person, role, personLink.characterName),
        );
      }
    }

    final movie = results[2].isEmpty ? null : results[2].first;
    final show = results[3].isEmpty ? null : results[3].first;
    if (movie != null) {
      draft
        ..type = MediaType.movie
        ..typeRowId = movie['movie_id'] as int
        ..runtime = movie['runtime'] as int?;
    } else if (show != null) {
      draft
        ..type = MediaType.tvShow
        ..typeRowId = show['tvshow_id'] as int
        ..seasonCount = show['season_count'] as int?
        ..episodeCount = show['episode_count'] as int?
        ..episodeRuntime = show['episode_runtime'] as int?;
    }

    return draft;
  }

  Future<Media> updateMedia(MediaDraft draft) async {
    final mediaId = draft.mediaId!;
    final (poster, backdrop) = await _uploadImages(draft);

    final media = fromJson(
      await putJson("Media/Update/$mediaId", {
        'media_id': mediaId,
        'title': draft.title,
        'description': draft.description,
        'release_date': draft.releaseDate!.toIso8601String(),
        'media_status_id': draft.statusId,
        'rating': draft.rating,
        'picture': poster,
        'backdrop': backdrop,
        'language_id': draft.language!.language_id,
        'streaming_service_id': draft.streamingService!.streaming_service_id,
        'trailerUrl': draft.trailerUrl,
      }),
    );

    try {
      // Every change below is independent of the others
      final changes = <Future<void>>[];

      final showDetails = {
        'media_id': mediaId,
        'season_count': draft.seasonCount,
        'episode_count': draft.episodeCount,
        'episode_runtime': draft.episodeRuntime,
      };
      if (draft.typeRowId == null) {
        // Saved before its type was linked, so it's linked now
        if (draft.type == MediaType.movie) {
          changes.add(
            postJson("Movie/Insert", {
              'media_id': mediaId,
              'runtime': draft.runtime,
            }),
          );
        } else {
          changes.add(postJson("TVShow/Insert", showDetails));
        }
      } else if (draft.type == MediaType.movie) {
        changes.add(
          putJson("Movie/Update/${draft.typeRowId}", {
            'movie_id': draft.typeRowId,
            'media_id': mediaId,
            'runtime': draft.runtime,
          }),
        );
      } else {
        changes.add(
          putJson("TVShow/Update/${draft.typeRowId}", {
            'tvshow_id': draft.typeRowId,
            ...showDetails,
          }),
        );
      }

      final keptGenres = draft.genres.map((g) => g.genre_id).toSet();
      for (final entry in draft._genreLinks.entries) {
        if (!keptGenres.contains(entry.key)) {
          changes.add(send("DELETE", "GenreMedia/Delete?id=${entry.value}"));
        }
      }
      for (final genre in draft.genres) {
        if (!draft._genreLinks.containsKey(genre.genre_id)) {
          changes.add(
            postJson("GenreMedia/Insert", {
              'media_id': mediaId,
              'genre_id': genre.genre_id,
            }),
          );
        }
      }

      // Someone who keeps the same role keeps their link, with only the character name updated
      final unmatched = [...draft._personLinks];
      for (final member in draft.castAndCrew) {
        final index = unmatched.indexWhere(
          (l) =>
              l.personId == member.person.person_id &&
              l.crewRoleId == member.role.id,
        );
        if (index == -1) {
          changes.add(
            linkPersonToMedia(
              mediaId: mediaId,
              personId: member.person.person_id!,
              role: member.role,
              characterName: member.characterName,
            ),
          );
          continue;
        }

        final link = unmatched.removeAt(index);
        final characterName = member.role.isActor
            ? member.characterName.trim()
            : "";
        if (link.characterName != characterName) {
          changes.add(
            putJson("MediaPersonRole/Update/${link.id}", {
              'mediapersonrole_id': link.id,
              'media_id': mediaId,
              'person_id': link.personId,
              'crew_role_id': member.role.id,
              'character_name': characterName.isEmpty ? null : characterName,
            }),
          );
        }
      }
      for (final link in unmatched) {
        changes.add(send("DELETE", "MediaPersonRole/Delete?id=${link.id}"));
      }

      changes.add(_saveTags(mediaId, draft.tags));

      await Future.wait(changes);
    } on ApiException catch (e) {
      throw ApiException(
        "\"${draft.title}\" was saved, but not all of its changes were: "
        "${e.message}",
      );
    }

    return media;
  }

  Future<(String?, String?)> _uploadImages(MediaDraft draft) async {
    final images = await Future.wait<String?>([
      draft.poster == null
          ? Future.value(draft.existingPoster)
          : uploadImage(draft.poster!),
      draft.backdrop == null
          ? Future.value(draft.existingBackdrop)
          : uploadImage(draft.backdrop!),
    ]);
    return (images[0], images[1]);
  }

  Future<Media> createMedia(MediaDraft draft) async {
    final (poster, backdrop) = await _uploadImages(draft);

    final media = fromJson(
      await postJson("Media/Insert", {
        'title': draft.title,
        'description': draft.description,
        'release_date': draft.releaseDate!.toIso8601String(),
        'media_status_id': draft.statusId,
        'rating': draft.rating,
        'picture': poster,
        'backdrop': backdrop,
        'language_id': draft.language!.language_id,
        'streaming_service_id': draft.streamingService!.streaming_service_id,
        'trailerUrl': draft.trailerUrl,
      }),
    );
    final mediaId = media.media_id!;

    // The media exists from here on, so a failure below leaves it partly set up
    try {
      await Future.wait<void>([
        if (draft.type == MediaType.movie)
          postJson("Movie/Insert", {
            'media_id': mediaId,
            'runtime': draft.runtime,
          })
        else
          postJson("TVShow/Insert", {
            'media_id': mediaId,
            'season_count': draft.seasonCount,
            'episode_count': draft.episodeCount,
            'episode_runtime': draft.episodeRuntime,
          }),
        for (final genre in draft.genres)
          postJson("GenreMedia/Insert", {
            'media_id': mediaId,
            'genre_id': genre.genre_id,
          }),
        for (final member in draft.castAndCrew)
          linkPersonToMedia(
            mediaId: mediaId,
            personId: member.person.person_id!,
            role: member.role,
            characterName: member.characterName,
          ),
        if (draft.tags.isNotEmpty) _saveTags(mediaId, draft.tags),
      ]);
    } on ApiException catch (e) {
      throw ApiException(
        "\"${draft.title}\" was saved, but not everything was linked to it: "
        "${e.message}",
      );
    }

    return media;
  }
}
