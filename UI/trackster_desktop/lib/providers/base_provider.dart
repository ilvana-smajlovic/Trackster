import 'package:http_parser/http_parser.dart' show MediaType;

import 'dart:io' show HttpStatus;
import 'dart:convert';

import 'package:trackster_desktop/providers/auth_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

String? imageUrl(String? image) {
  if (image == null || image.isEmpty) return null;
  return image.startsWith('/')
      ? "${BaseProvider._baseUrl}${image.substring(1)}"
      : image;
}

class ApiException implements Exception {
  final String message;

  ApiException(this.message);

  @override
  String toString() => message;
}

class SessionExpiredException extends ApiException {
  SessionExpiredException()
    : super("Your session has expired. Please log in again.");
}

String apiErrorMessage(http.Response response) {
  try {
    final errors = jsonDecode(response.body)['errors'];
    if (errors is Map) {
      // "ERROR" is the API's stand-in for a crash, which says nothing useful
      final messages = errors.entries
          .where((entry) => entry.key != 'ERROR')
          .expand(
            (entry) =>
                entry.value is List ? entry.value as List : [entry.value],
          )
          .map((message) => message.toString())
          .where((message) => message.isNotEmpty)
          .toList();
      if (messages.isNotEmpty) return messages.join('\n');
    }
  } on FormatException {
    // Not JSON, e.g. an empty body; described by its status below
  }
  final status = response.statusCode;
  if (status >= HttpStatus.internalServerError) {
    return "The server ran into a problem ($status). Please try again later.";
  }
  if (status == HttpStatus.forbidden) {
    return "You don't have permission to do that.";
  }
  if (status == HttpStatus.notFound) return "That wasn't found on the server.";
  return "The server refused the request ($status).";
}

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
  throw ApiException(apiErrorMessage(response));
}

const _apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:7023',
);

abstract class BaseProvider<T> with ChangeNotifier {
  // Always ending in "/", so endpoints can be added straight after it
  static final String _baseUrl = _apiBaseUrl.endsWith('/')
      ? _apiBaseUrl
      : '$_apiBaseUrl/';
  String _endpoint = "";

  BaseProvider(String endpoint) {
    _endpoint = endpoint;
  }

  String get baseUrl => _baseUrl;

  static String get apiBaseUrl => _baseUrl;
  String get endpoint => _endpoint;

  T fromJson(dynamic data);

  bool isValidResponse(http.Response response) => checkResponse(response);

  Map<String, String> createHeaders() => {
    "Content-Type": "application/json",
    ...authorizationHeader(),
  };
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
