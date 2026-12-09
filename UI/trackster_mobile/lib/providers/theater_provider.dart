import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:trackster_mobile/models/theater.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class TheaterProvider extends BaseProvider<Theater> {
  TheaterProvider() : super("Theater");

  @override
  Theater fromJson(data) {
    return Theater.fromJson(data);
  }

  // Theaters around a point
  Future<List<Theater>> search({
    required double latitude,
    required double longitude,
    required String language,
    String query = '',
  }) async {
    final uri = Uri.parse("${baseUrl}Theater/Search").replace(
      queryParameters: {
        'latitude': '$latitude',
        'longitude': '$longitude',
        'language': language,
        if (query.isNotEmpty) 'query': query,
      },
    );

    final response = await http.get(uri, headers: createHeaders());
    isValidResponse(response);

    return (jsonDecode(response.body) as List).map(fromJson).toList();
  }
}
