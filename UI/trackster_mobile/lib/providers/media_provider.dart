import 'dart:convert';

import 'package:trackster_mobile/models/media.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:http/http.dart' as http;

import '../models/watch_option.dart';
import '../models/recommendation.dart';

class MediaProvider extends BaseProvider<Media> {
  static const sectionSize = 6;
  static const searchResultCount = 20;

  List<Media> trending = [];
  List<Media> upcoming = [];
  List<Media> searchResults = [];

  bool _isLoading = false;
  bool _isSearching = false;
  // Answers to older searches can arrive after newer ones; only the last counts
  int _searchNumber = 0;

  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;

  MediaProvider() : super("Media");

  @override
  Media fromJson(data) {
    return Media.fromJson(data);
  }

  Future<void> loadHomeSections() async {
    _isLoading = true;
    notifyListeners();

    try {
      final page = {'page': '0', 'page_size': '$sectionSize'};
      final results = await Future.wait([
        getAll(
          subRoute: "Media/GetList",
          queryParams: {...page, 'order_by': 'popular'},
        ),
        getAll(
          subRoute: "Media/GetList",
          queryParams: {...page, 'upcoming': 'true'},
        ),
      ]);
      trending = results[0];
      upcoming = results[1];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    final number = ++_searchNumber;
    if (query.trim().isEmpty) {
      searchResults = [];
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();
    try {
      final results = await getAll(
        subRoute: "Media/GetList",
        queryParams: {
          'title': query.trim(),
          'page': '0',
          'page_size': '$searchResultCount',
        },
      );
      if (number == _searchNumber) searchResults = results;
    } finally {
      if (number == _searchNumber) {
        _isSearching = false;
        notifyListeners();
      }
    }
  }

  Future<Media> getMediaById(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      return await super.getById("GetById", id);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // "More like this", each with what it shares with this title
  Future<List<SimilarMedia>> getRecommendations(
    int mediaId, {
    int count = 10,
  }) async {
    final url = Uri.parse(
      '$baseUrl$endpoint/Recommendations/$mediaId?count=$count',
    );
    final response = await http.get(url, headers: createHeaders());

    isValidResponse(response);
    final List<dynamic> data = jsonDecode(response.body);
    return data
        .map((item) => SimilarMedia.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // "For you": titles users with similar taste enjoyed, with the reasons
  Future<List<Recommendation>> getForYou({int count = 10}) async {
    final url = Uri.parse('$baseUrl$endpoint/ForYou?count=$count');
    final response = await http.get(url, headers: createHeaders());

    isValidResponse(response);
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((item) => Recommendation.fromJson(item)).toList();
  }

  // "Watch on": the streaming services the API found for the title
  Future<List<WatchOption>> getWatchOptions(int mediaId) async {
    final url = Uri.parse('$baseUrl$endpoint/WatchOptions/$mediaId');
    final response = await http.get(url, headers: createHeaders());

    isValidResponse(response);
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((item) => WatchOption.fromJson(item)).toList();
  }
}
