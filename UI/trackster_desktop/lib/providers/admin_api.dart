import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:trackster_desktop/providers/base_provider.dart';

class CrewRole {
  final int id;
  final String name;

  CrewRole(this.id, this.name);

  factory CrewRole.fromJson(Map<String, dynamic> json) =>
      CrewRole(json['crew_role_id'] as int, json['crew_role_name'] as String);

  bool get isActor => name.toLowerCase() == "actor";

  @override
  bool operator ==(Object other) => other is CrewRole && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

// The API's page sizes: 20 unless asked for more, and never more than 100
const defaultPageSize = 20;
const maxPageSize = 100;

class PageOf<T> {
  final List<T> items;
  final int total;

  const PageOf(this.items, this.total);
}

class PickedImage {
  final Uint8List bytes;
  final String fileName;

  PickedImage(this.bytes, this.fileName);
}

mixin AdminApi<T> on BaseProvider<T> {
  Future<String> uploadImage(PickedImage image) async {
    final request = http.MultipartRequest(
      "POST",
      Uri.parse("${baseUrl}Media/UploadImage"),
    );
    request.headers['Authorization'] = createHeaders()['Authorization']!;
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        image.bytes,
        filename: image.fileName,
        contentType: imageMediaType(image.bytes),
      ),
    );

    final response = await http.Response.fromStream(await request.send());
    try {
      checkResponse(response);
    } on SessionExpiredException {
      rethrow;
    } on ApiException catch (e) {
      throw ApiException("Couldn't upload ${image.fileName}: ${e.message}");
    }
    return jsonDecode(response.body)['path'] as String;
  }

  Future<Map<String, dynamic>> postJson(
    String route,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl$route"),
      headers: createHeaders(),
      body: jsonEncode(body),
    );
    checkResponse(response);
    // Some actions answer with no body
    if (response.body.isEmpty) return {};
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> putJson(
    String route,
    Map<String, dynamic> body,
  ) async {
    final response = await http.put(
      Uri.parse("$baseUrl$route"),
      headers: createHeaders(),
      body: jsonEncode(body),
    );
    checkResponse(response);
    if (response.body.isEmpty) return {};
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // For actions without a request body; returns the decoded response, if any
  Future<dynamic> send(String method, String route) async {
    final request = http.Request(method, Uri.parse("$baseUrl$route"))
      ..headers.addAll(createHeaders());
    final response = await http.Response.fromStream(await request.send());
    checkResponse(response);
    return response.body.isEmpty ? null : jsonDecode(response.body);
  }

  // One page of a list endpoint and how many there are in all
  Future<PageOf<R>> getPage<R>(
    String route,
    R Function(Map<String, dynamic>) fromJson, {
    required int page,
    int pageSize = defaultPageSize,
  }) async {
    final json = await _page(route, page, pageSize);
    return PageOf(
      (json['resultList'] as List)
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList(),
      json['count'] as int? ?? 0,
    );
  }

  // Every page of a short list (dropdowns, a title's cast), 100 at a time
  Future<List<R>> getList<R>(
    String route,
    R Function(Map<String, dynamic>) fromJson,
  ) async =>
      (await getAllJson(route))
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();

  // The same for lists of plain values, such as tag names
  Future<List<dynamic>> getAllJson(String route) async {
    final items = <dynamic>[];
    for (var page = 0; ; page++) {
      final json = await _page(route, page, maxPageSize);
      final list = json['resultList'] as List;
      items.addAll(list);
      if (list.isEmpty || items.length >= (json['count'] as int? ?? 0)) {
        return items;
      }
    }
  }

  Future<Map<String, dynamic>> _page(String route, int page, int size) async {
    final separator = route.contains('?') ? '&' : '?';
    final response = await http.get(
      Uri.parse("$baseUrl$route${separator}page=$page&page_size=$size"),
      headers: createHeaders(),
    );
    checkResponse(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> linkPersonToMedia({
    required int mediaId,
    required int personId,
    required CrewRole role,
    String characterName = "",
  }) async {
    await postJson("MediaPersonRole/Insert", {
      'media_id': mediaId,
      'person_id': personId,
      'crew_role_id': role.id,
      'character_name': role.isActor && characterName.trim().isNotEmpty
          ? characterName.trim()
          : null,
    });
  }
}
