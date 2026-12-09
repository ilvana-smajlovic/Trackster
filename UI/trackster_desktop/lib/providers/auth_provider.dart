import 'dart:io' show HttpStatus;

import 'package:trackster_desktop/models/constants.dart';

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'package:trackster_desktop/models/user.dart';
import 'package:trackster_desktop/providers/base_provider.dart';

class AuthProvider extends BaseProvider<User> {
  AuthProvider() : super("User");

  @override
  User fromJson(data) => User.fromJson(data);

  static String? username;
  // The JWT from User/Login, sent as "Authorization: Bearer"; never the password
  static String? token;
  static int? userId;

  static User? user;

  static final navigatorKey = GlobalKey<NavigatorState>();

  static void setUser(User user) {
    userId = user.user_id;
  }

  static bool _handlingExpiry = false;

  static Future<void> sessionExpired() async {
    if (_handlingExpiry || username == null) return;
    _handlingExpiry = true;
    try {
      username = null;
      token = null;
      userId = null;
      user = null;
      final navigator = navigatorKey.currentState;
      if (navigator == null) return;
      navigator.pushNamedAndRemoveUntil('/login', (_) => false);
      final context = navigatorKey.currentContext;
      if (context != null && context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text("Your session has expired. Please log in again."),
          ),
        );
      }
    } finally {
      _handlingExpiry = false;
    }
  }

  // Ends the session on the server too, so the JWT stops working
  static Future<void> logout() async {
    if (token != null) {
      try {
        await http
            .post(
              Uri.parse("${BaseProvider.apiBaseUrl}User/Logout"),
              headers: authorizationHeader(),
            )
            .timeout(const Duration(seconds: 8));
      } catch (e) {
        debugPrint("Couldn't end the session on the API: $e");
      }
    }
    username = null;
    token = null;
    userId = null;
    user = null;
  }

  Future<User?> login(String username, String password) async {
    try {
      // In the body only, so the password never ends up in a URL or a log
      final url = Uri.parse("${baseUrl}User/Login");
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode == HttpStatus.ok) {
        final session = jsonDecode(response.body);
        final userJson = session['user'];
        // The JWT sent as "Authorization: Bearer" from now on
        final token = session['access_token'] as String?;
        if (userJson == null || token == null) {
          return null;
        }
        // This app is only for admins
        if (userJson['user_role']?['user_role_name'] != Roles.admin) {
          // Don't leave the session the API just made behind
          AuthProvider.username = username;
          AuthProvider.token = token;
          await logout();
          throw LoginException("Only admins can log in here");
        }
        user = User.fromJson(userJson);

        AuthProvider.username = username;
        AuthProvider.token = token;

        return user;
      } else if (response.statusCode == HttpStatus.badRequest) {
        final message = apiErrorMessage(response);
        // A wrong username or password
        if (message == invalidLoginMessage) {
          return null;
        }
        throw LoginException(message);
      } else {
        // A server error is said as such, not as a wrong password
        throw LoginException(apiErrorMessage(response));
      }
    } on LoginException {
      rethrow;
    } on FormatException {
      throw LoginException("The server sent an answer the app can't read.");
    } catch (e) {
      // The request didn't get an answer at all
      throw LoginException(
        "Unable to connect to the server at $baseUrl. Check that the API is running.",
      );
    }
  }
}

const invalidLoginMessage = "Invalid username or password";

class LoginException implements Exception {
  final String message;

  LoginException(this.message);

  @override
  String toString() => message;
}
