import 'package:http_parser/http_parser.dart' show MediaType;

import 'dart:io' show HttpStatus;
import 'dart:convert';

import 'package:trackster_mobile/models/search_result.dart';
import 'package:trackster_mobile/providers/api_errors.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

// Every provider file gets the error types along with BaseProvider
export 'package:trackster_mobile/providers/api_errors.dart';

const _apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:7023',
);

String? apiImageUrl(String? image) {
  if (image == null || image.isEmpty) return null;
  return image.startsWith('/')
      ? "${BaseProvider._baseUrl}${image.substring(1)}"
      : image;
}

String? profilePictureUrl(String? picture) => apiImageUrl(picture);

Map<String, String> authorizationHeader() {
  final token = AuthProvider.token;
  return token == null ? {} : {'Authorization': 'Bearer $token'};
}

bool checkResponse(http.Response response) {
  final status = response.statusCode;
  if (status >= HttpStatus.ok && status < HttpStatus.multipleChoices) {
    return true;
  }
  if (status == HttpStatus.unauthorized) {
    AuthProvider.sessionExpired();
    throw SessionExpiredException();
  }
  throw ApiException.fromResponse(response);
}

abstract class BaseProvider<T> with ChangeNotifier {
  // Always ending in "/", so endpoints can be added straight after it
  static final _baseUrl = _apiBaseUrl.endsWith('/')
      ? _apiBaseUrl
      : '$_apiBaseUrl/';

  // For calls made before any provider exists, like signing back in on start
  static String get apiBaseUrl => _baseUrl;
  String _endpoint = "";

  BaseProvider(String endpoint) {
    _endpoint = endpoint;
  }

  String get baseUrl => _baseUrl;
  String get endpoint => _endpoint;

  // The API's page sizes: 20 unless asked for more, and never more than 100
  static const defaultPageSize = 20;
  static const maxPageSize = 100;

  // One page of a list endpoint and its total
  Future<SearchResult<T>> getPage(
    String subRoute, {
    Map<String, String>? queryParams,
    int page = 0,
    int pageSize = defaultPageSize,
  }) async {
    final uri = Uri.parse("$_baseUrl$subRoute").replace(
      queryParameters: {
        ...?queryParams,
        'page': '$page',
        'page_size': '$pageSize',
      },
    );
    final response = await http.get(uri, headers: createHeaders());
    isValidResponse(response);

    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic> || data['resultList'] is! List) {
      throw FormatException("Expected a page of results from ${uri.path}");
    }
    return SearchResult<T>()
      ..count = data['count'] as int? ?? 0
      ..result = (data['resultList'] as List).map(fromJson).toList();
  }

  // The page asked for in [queryParams], or else every page of a short list (100 at a time)
  Future<List<T>> getAll({
    required String subRoute,
    Map<String, String>? queryParams,
  }) async {
    if (queryParams?.containsKey('page') ?? false) {
      final rest = {...queryParams!}..remove('page');
      final size = int.tryParse(rest.remove('page_size') ?? '');
      return (await getPage(
        subRoute,
        queryParams: rest,
        page: int.parse(queryParams['page']!),
        pageSize: size ?? defaultPageSize,
      )).result;
    }

    final items = <T>[];
    for (var page = 0; ; page++) {
      final result = await getPage(
        subRoute,
        queryParams: queryParams,
        page: page,
        pageSize: maxPageSize,
      );
      items.addAll(result.result);
      if (result.result.isEmpty || items.length >= result.count) {
        return items;
      }
    }
  }

  // Errors are passed on as they are, so the API's message (e.g. a validation error) reaches the screen
  Future<T> insert(String? subRoute, dynamic request) async {
    var uri = Uri.parse("$_baseUrl$subRoute");
    var response = await http.post(
      uri,
      headers: createHeaders(),
      body: jsonEncode(request),
    );
    isValidResponse(response);
    return fromJson(jsonDecode(response.body));
  }

  T fromJson(dynamic data);

  bool isValidResponse(http.Response response) => checkResponse(response);

  Map<String, String> createHeaders() => {
    "Content-Type": "application/json",
    ...authorizationHeader(),
  };

  Future<T> getById(String subRoute, int id) async {
    var uri = Uri.parse("$_baseUrl$_endpoint/$subRoute/$id");
    var response = await http.get(uri, headers: createHeaders());
    isValidResponse(response);
    return fromJson(jsonDecode(response.body));
  }
}

Map<String, String>? imageHeaders(String? url) =>
    url != null && url.startsWith(BaseProvider.apiBaseUrl)
    ? authorizationHeader()
    : null;

// The MIME type to declare for an uploaded picture, from its first bytes
MediaType imageMediaType(List<int> bytes) {
  bool startsWith(List<int> signature) =>
      bytes.length >= signature.length &&
      List.generate(
        signature.length,
        (i) => bytes[i] == signature[i],
      ).every((same) => same);

  if (startsWith(const [0xFF, 0xD8, 0xFF])) return MediaType('image', 'jpeg');
  if (startsWith(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
    return MediaType('image', 'png');
  }
  return MediaType('application', 'octet-stream');
}
