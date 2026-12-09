import 'dart:async';

import 'package:trackster_desktop/models/admin_review.dart';
import 'package:trackster_desktop/models/constants.dart';
import 'package:trackster_desktop/providers/admin_api.dart';
import 'package:trackster_desktop/providers/base_provider.dart';

class ReferenceKind {
  final String title;
  final String singular;
  final String endpoint;
  final String idField;
  final String nameField;
  final bool hasUrl;
  final int maxLength;
  final String usedBy;
  final bool deleteDetaches;
  final String? note;
  // Entries the API's code depends on: they can't be renamed or deleted
  final List<String> builtIn;
  final String? builtInReason;

  const ReferenceKind({
    required this.title,
    required this.singular,
    required this.endpoint,
    required this.idField,
    required this.nameField,
    this.hasUrl = false,
    this.maxLength = 50,
    this.usedBy = "titles",
    this.deleteDetaches = false,
    this.note,
    this.builtIn = const [],
    this.builtInReason,
  });

  bool isBuiltIn(ReferenceItem item) =>
      builtIn.any((name) => name.toLowerCase() == item.name.toLowerCase());

  static const genres = ReferenceKind(
    title: "Genres",
    singular: "genre",
    endpoint: "Genre",
    idField: "genre_id",
    nameField: "genre_name",
  );
  static const languages = ReferenceKind(
    title: "Languages",
    singular: "language",
    endpoint: "Language",
    idField: "language_id",
    nameField: "language_name",
  );
  static const streamingServices = ReferenceKind(
    title: "Streaming services",
    singular: "streaming service",
    endpoint: "StreamingService",
    idField: "streaming_service_id",
    nameField: "service_name",
    hasUrl: true,
  );
  static const crewRoles = ReferenceKind(
    title: "Crew roles",
    singular: "crew role",
    endpoint: "CrewRole",
    idField: "crew_role_id",
    nameField: "crew_role_name",
    usedBy: "cast and crew entries",
    note: "Actor can't be renamed or deleted: characters depend on it.",
    builtIn: ["Actor"],
    builtInReason: "actors' character names depend on it",
  );
  static const tags = ReferenceKind(
    title: "Tags",
    singular: "tag",
    endpoint: "Tag",
    idField: "tag_id",
    nameField: "name",
    maxLength: 40,
    deleteDetaches: true,
    note: "Tags are also added on a title's form, and saved in lowercase.",
  );

  static const genders = ReferenceKind(
    title: "Genders",
    singular: "gender",
    endpoint: "Gender",
    idField: "gender_id",
    nameField: "gender_name",
    usedBy: "people and users",
    note: "Picked on a person's form and in users' profiles.",
  );
  static const mediaStatuses = ReferenceKind(
    title: "Title statuses",
    singular: "status",
    endpoint: "MediaStatus",
    idField: "media_status_id",
    nameField: "status_name",
    note: "Where a title is in its life, e.g. Released or Upcoming.",
  );
  static const reviewStatuses = ReferenceKind(
    title: "Review statuses",
    singular: "review status",
    endpoint: "ReviewStatus",
    idField: "review_status_id",
    nameField: "status_name",
    usedBy: "reviews",
    note:
        "Pending, Approved and Rejected can't be renamed or deleted: "
        "review moderation moves reviews between them.",
    builtIn: ReviewStatus.names,
    builtInReason: "review moderation depends on it",
  );
  static const userRoles = ReferenceKind(
    title: "User roles",
    singular: "user role",
    endpoint: "UserRole",
    idField: "user_role_id",
    nameField: "user_role_name",
    usedBy: "users",
    note:
        "Admin and Regular can't be renamed or deleted: "
        "the app's permissions depend on them.",
    builtIn: [Roles.admin, Roles.regular],
    builtInReason: "the app's permissions depend on it",
  );

  static const all = [
    genres,
    languages,
    streamingServices,
    crewRoles,
    tags,
    genders,
    mediaStatuses,
    reviewStatuses,
    userRoles,
  ];
}

class ReferenceItem {
  final int id;
  final String name;
  final String? url;

  ReferenceItem(this.id, this.name, this.url);
}

class ReferenceDataProvider extends BaseProvider<ReferenceItem>
    with AdminApi<ReferenceItem> {
  ReferenceDataProvider() : super("");

  ReferenceKind kind = ReferenceKind.genres;
  String _search = "";
  List<ReferenceItem> items = [];
  Map<int, int> usage = {};
  bool isLoading = false;
  String? loadError;
  // The entry added or changed last; listed first until another list opens
  int? recentId;

  int _request = 0;
  Timer? _debounce;

  @override
  ReferenceItem fromJson(data) => _item(kind, data);

  static ReferenceItem _item(ReferenceKind kind, Map<String, dynamic> json) =>
      ReferenceItem(
        json[kind.idField] as int,
        json[kind.nameField] as String,
        kind.hasUrl ? json['url'] as String? : null,
      );

  int usesOf(ReferenceItem item) => usage[item.id] ?? 0;

  void start() {
    _search = "";
    open(ReferenceKind.genres);
  }

  void open(ReferenceKind value) {
    kind = value;
    items = [];
    recentId = null;
    usage = {};
    _debounce?.cancel();
    load();
  }

  // Searches on the API, after a pause in typing
  void search(String text) {
    _search = text.trim();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), load);
  }

  Future<void> load() async {
    final request = ++_request;
    final current = kind;
    isLoading = true;
    loadError = null;
    notifyListeners();
    try {
      final query = _search.isEmpty
          ? ""
          : "?${Uri(queryParameters: {'name': _search}).query}";
      final results = await Future.wait([
        getList(
          "${current.endpoint}/GetList$query",
          (json) => _item(current, json),
        ),
        send("GET", "${current.endpoint}/Usage"),
      ]);
      if (request != _request) return;
      items = results[0] as List<ReferenceItem>;
      final recent = items.where((i) => i.id == recentId).toList();
      if (recent.isNotEmpty) {
        items = [...recent, ...items.where((i) => i.id != recentId)];
      }
      usage = {
        for (final entry in (results[1] as Map<String, dynamic>).entries)
          int.parse(entry.key): entry.value as int,
      };
    } catch (e) {
      if (request != _request) return;
      loadError = "Couldn't load the ${current.title.toLowerCase()}: $e";
    } finally {
      if (request == _request) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Map<String, dynamic> _body(ReferenceKind kind, String name, String? url) => {
    kind.nameField: name.trim(),
    if (kind.hasUrl) 'url': url?.trim() ?? "",
  };

  // Adds a new entry when [item] is null, otherwise changes it, and shows it
  // at the top of the list. Throws the API's reason (e.g. "already exists")
  // for the form to show.
  Future<Map<String, dynamic>> save(
    ReferenceItem? item,
    String name,
    String? url,
  ) async {
    final saved = item == null
        ? await postJson("${kind.endpoint}/Insert", _body(kind, name, url))
        : await putJson(
            "${kind.endpoint}/Update/${item.id}",
            _body(kind, name, url),
          );
    recentId = saved[kind.idField] as int? ?? item?.id;
    await load();
    return saved;
  }

  // Adds an entry to any of the lists, from another form (e.g. a new language while adding a title)
  Future<Map<String, dynamic>> insertInto(
    ReferenceKind kind,
    String name,
    String? url,
  ) => postJson("${kind.endpoint}/Insert", _body(kind, name, url));

  Future<void> remove(ReferenceItem item) async {
    await send("DELETE", "${kind.endpoint}/Delete?id=${item.id}");
    await load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
