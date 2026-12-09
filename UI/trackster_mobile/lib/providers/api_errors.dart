import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:trackster_mobile/l10n/l10n.dart';

class ApiException implements Exception {
  final int statusCode;
  final String? serverMessage;

  ApiException(this.statusCode, this.serverMessage);

  // Pulls the message out of the API's {"errors": {"userError": [...]}} body
  factory ApiException.fromResponse(http.Response response) {
    return ApiException(response.statusCode, _serverMessage(response));
  }

  bool get isUserError =>
      statusCode >= HttpStatus.badRequest &&
      statusCode < HttpStatus.internalServerError;

  @override
  String toString() => serverMessage ?? "The server answered $statusCode";

  static String? _serverMessage(http.Response response) {
    try {
      final errors = jsonDecode(response.body)['errors'];
      if (errors is! Map) return null;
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
      return messages.isEmpty ? null : messages.join('\n');
    } on FormatException {
      // Not JSON, e.g. an empty body or a proxy's error page
      return null;
    }
  }
}

class SessionExpiredException extends ApiException {
  SessionExpiredException() : super(401, null);

  @override
  String toString() => "Your session has expired. Please log in again.";
}

String errorText(BuildContext context, Object error, String fallback) {
  final l10n = context.l10n;
  if (error is SessionExpiredException) return l10n.sessionExpired;
  if (error is ApiException &&
      error.isUserError &&
      error.serverMessage != null) {
    return error.serverMessage!;
  }
  if (error is SocketException ||
      error is http.ClientException ||
      error is TimeoutException) {
    return l10n.cannotConnect;
  }
  if (error is ApiException &&
      error.statusCode >= HttpStatus.internalServerError) {
    return "$fallback ${l10n.serverErrorSuffix}";
  }
  return fallback;
}
