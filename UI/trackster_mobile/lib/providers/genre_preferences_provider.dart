import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:trackster_mobile/models/genre.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class GenrePreferencesProvider extends BaseProvider<Genre> {
  static const maxGenres = 10;

  GenrePreferencesProvider() : super("UserPreference");

  @override
  Genre fromJson(data) => Genre.fromJson(data);

  Future<List<Genre>> allGenres() async {
    final response = await http.get(
      Uri.parse("${baseUrl}Genre/GetList"),
      headers: createHeaders(),
    );
    checkResponse(response);
    return (jsonDecode(response.body)['resultList'] as List)
        .map((g) => fromJson(g))
        .toList();
  }

  Future<List<Genre>> mine() async {
    final response = await http.get(
      Uri.parse("${baseUrl}UserPreference/Mine"),
      headers: createHeaders(),
    );
    checkResponse(response);
    return (jsonDecode(response.body) as List).map((g) => fromJson(g)).toList();
  }

  // Replaces the favourites with these genres
  Future<List<Genre>> save(Iterable<int> genreIds) async {
    final response = await http.put(
      Uri.parse("${baseUrl}UserPreference/SetMine"),
      headers: createHeaders(),
      body: jsonEncode({'genre_ids': genreIds.toList()}),
    );
    checkResponse(response);
    return (jsonDecode(response.body) as List).map((g) => fromJson(g)).toList();
  }
}
