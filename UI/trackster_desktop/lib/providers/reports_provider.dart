import 'package:trackster_desktop/models/constants.dart';

import 'dart:async';

import 'package:trackster_desktop/models/genre.dart';
import 'package:trackster_desktop/providers/admin_api.dart';
import 'package:trackster_desktop/providers/base_provider.dart';

class TitleReportRow {
  final int mediaId;
  final String title;
  final String type;
  final int releaseYear;
  final List<String> genres;
  final String status;
  final double? averageRating;
  final int reviewCount;
  final int pendingReviewCount;
  final int watchlistCount;
  final int finishedCount;
  final int favoriteCount;

  TitleReportRow({
    required this.mediaId,
    required this.title,
    required this.type,
    required this.releaseYear,
    required this.genres,
    required this.status,
    required this.averageRating,
    required this.reviewCount,
    required this.pendingReviewCount,
    required this.watchlistCount,
    required this.finishedCount,
    required this.favoriteCount,
  });

  factory TitleReportRow.fromJson(Map<String, dynamic> json) => TitleReportRow(
    mediaId: json['media_id'] as int,
    title: json['title'] as String? ?? "",
    type: json['type'] as String? ?? "",
    releaseYear: json['release_year'] as int? ?? 0,
    genres: (json['genres'] as List? ?? []).cast<String>(),
    status: json['status'] as String? ?? "",
    averageRating: (json['average_rating'] as num?)?.toDouble(),
    reviewCount: json['review_count'] as int? ?? 0,
    pendingReviewCount: json['pending_review_count'] as int? ?? 0,
    watchlistCount: json['watchlist_count'] as int? ?? 0,
    finishedCount: json['finished_count'] as int? ?? 0,
    favoriteCount: json['favorite_count'] as int? ?? 0,
  );
}

class TitleReportFilter {
  final String search;
  final String? type;
  final Genre? genre;
  final String? status;

  const TitleReportFilter({
    this.search = "",
    this.type,
    this.genre,
    this.status,
  });

  static const types = {"movie": "Movies", "tvshow": "TV shows"};
  static const statuses = {
    MediaStates.active: "Active",
    MediaStates.draft: "Draft",
    MediaStates.hidden: "Hidden",
  };

  TitleReportFilter copyWith({
    String? search,
    String? Function()? type,
    Genre? Function()? genre,
    String? Function()? status,
  }) => TitleReportFilter(
    search: search ?? this.search,
    type: type == null ? this.type : type(),
    genre: genre == null ? this.genre : genre(),
    status: status == null ? this.status : status(),
  );

  Map<String, String> get query => {
    if (search.trim().isNotEmpty) 'search': search.trim(),
    'type': ?type,
    if (genre?.genre_id != null) 'genre_id': "${genre!.genre_id}",
    'status': ?status,
  };

  String describe() {
    final parts = [
      if (type != null) types[type]!,
      if (genre != null) "Genre: ${genre!.genre_name}",
      if (status != null) "Status: ${statuses[status]}",
      if (search.trim().isNotEmpty) "Title contains \"${search.trim()}\"",
    ];
    return parts.isEmpty ? "All titles" : parts.join(" · ");
  }
}

class ReportsProvider extends BaseProvider<TitleReportRow>
    with AdminApi<TitleReportRow> {
  ReportsProvider() : super("Dashboard");

  @override
  TitleReportRow fromJson(data) => TitleReportRow.fromJson(data);

  TitleReportFilter filter = const TitleReportFilter();
  List<TitleReportRow> rows = [];
  List<Genre> genres = [];
  bool isLoading = false;
  String? loadError;

  int _request = 0;
  Timer? _debounce;

  Future<void> start() async {
    filter = const TitleReportFilter();
    await Future.wait([_loadGenres(), load()]);
  }

  Future<void> _loadGenres() async {
    try {
      genres = await getList("Genre/GetList", Genre.fromJson);
      notifyListeners();
    } catch (e) {
      // The genre filter stays empty; the report itself still loads
      loadError ??= "Couldn't load the genres: $e";
      notifyListeners();
    }
  }

  void setFilter(TitleReportFilter value) {
    filter = value;
    _debounce?.cancel();
    load();
  }

  // Typing in the search box waits for a pause before asking the API
  void search(String text) {
    filter = filter.copyWith(search: text);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), load);
  }

  Future<void> load() async {
    final request = ++_request;
    isLoading = true;
    loadError = null;
    notifyListeners();
    try {
      // The report shows and prints every title, so every page is fetched
      final query = Uri(queryParameters: filter.query).query;
      final data = await getAllJson(
        "Dashboard/TitleReport${query.isEmpty ? "" : "?$query"}",
      );
      if (request != _request) return;
      rows = data
          .map((row) => TitleReportRow.fromJson(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (request != _request) return;
      loadError = "Couldn't load the report: $e";
    } finally {
      if (request == _request) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
