import 'dart:io' show HttpStatus;
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/push_notifications.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trackster_mobile/models/user.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:trackster_mobile/providers/user_provider.dart'
    show UserInputException;

class CurrentUserNotifier extends ChangeNotifier
    implements ValueListenable<User?> {
  User? _value;

  @override
  User? get value => _value;

  set value(User? user) {
    _value = user;
    notifyListeners();
  }
}

class AuthProvider extends BaseProvider<User> {
  AuthProvider() : super("User");

  @override
  User fromJson(data) => User.fromJson(data);

  static String? username;
  // The JWT from User/Login, sent as "Authorization: Bearer"; never the password
  static String? token;
  static int? userId;

  static final userNotifier = CurrentUserNotifier();

  static User? get user => userNotifier.value;
  static set user(User? value) => userNotifier.value = value;

  // Null means the username or password is wrong
  Future<User?> login(String username, String password) async {
    final response = await http
        .post(
          Uri.parse("${baseUrl}User/Login"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username': username, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == HttpStatus.badRequest) {
      if (_errorMessage(response) == 'This account has been banned') {
        throw AccountBannedException();
      }
      // Wrong username or password
      return null;
    }
    if (response.statusCode != HttpStatus.ok) {
      throw ApiException.fromResponse(response);
    }

    return _startSession(jsonDecode(response.body));
  }

  Future<User> _startSession(dynamic session) async {
    user = User.fromJson(session['user']);
    // Every request sends this JWT (see authorizationHeader)
    AuthProvider.username = user!.username;
    AuthProvider.token = session['access_token'] as String;
    await SavedSession.save(AuthProvider.username!, AuthProvider.token!);
    return user!;
  }

  static Future<bool> restoreSession() async {
    final saved = await SavedSession.load();
    if (saved == null) return false;

    AuthProvider.username = saved.username;
    AuthProvider.token = saved.token;
    try {
      final response = await http
          .get(
            Uri.parse("${BaseProvider.apiBaseUrl}User/Me"),
            headers: authorizationHeader(),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == HttpStatus.ok && response.body.isNotEmpty) {
        user = User.fromJson(jsonDecode(response.body));
        AuthProvider.username = user!.username;
        return true;
      }
      // The JWT ran out or its session ended
      if (response.statusCode == HttpStatus.unauthorized) {
        await _forget();
        return false;
      }
      // A server error: keep the session and try it anyway
      return true;
    } catch (_) {
      // Offline or the server is down: screens show their own errors
      return true;
    }
  }

  static Future<void> logout() async {
    if (AuthProvider.token != null) {
      try {
        // Ends the session the JWT belongs to
        await http
            .post(
              Uri.parse("${BaseProvider.apiBaseUrl}User/Logout"),
              headers: authorizationHeader(),
            )
            .timeout(const Duration(seconds: 8));
      } catch (e) {
        // Signed out on the phone anyway; the session runs out by itself
        debugPrint("Couldn't end the session on the server: $e");
      }
    }
    if (_googleInit != null) {
      await GoogleSignIn.instance.signOut().catchError((_) => null);
    }
    await _forget();
  }

  static bool _handlingExpiry = false;

  static Future<void> sessionExpired() async {
    if (_handlingExpiry || AuthProvider.username == null) return;
    _handlingExpiry = true;
    try {
      await _forget();
      final navigator = PushNotifications.navigatorKey.currentState;
      if (navigator == null) return;
      navigator.pushNamedAndRemoveUntil('/login', (_) => false);
      final context = PushNotifications.navigatorKey.currentContext;
      if (context != null && context.mounted) {
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text(context.l10n.sessionExpired)));
      }
    } finally {
      _handlingExpiry = false;
    }
  }

  static Future<void> _forget() async {
    await SavedSession.clear();
    AuthProvider.username = null;
    AuthProvider.token = null;
    AuthProvider.userId = null;
    user = null;
  }

  // After the password is changed the server ends every session, this one included
  Future<void> renewSession(String password) async {
    final name = AuthProvider.username;
    if (name == null) return;
    await login(name, password);
  }

  Future<User> register({
    required String username,
    required String email,
    required String password,
    required String passwordRepeat,
  }) async {
    final response = await http
        .post(
          Uri.parse("${baseUrl}User/Register"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username,
            'email': email,
            'password': password,
            'password_repeat': passwordRepeat,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == HttpStatus.badRequest) {
      throw UserInputException(_errorMessage(response));
    }
    if (response.statusCode != HttpStatus.ok) {
      throw ApiException.fromResponse(response);
    }

    // Logs in the usual way, so the new account stays signed in too
    final created = User.fromJson(jsonDecode(response.body));
    final loggedIn = await login(created.username ?? username, password);
    if (loggedIn == null) {
      throw Exception("Sign-up worked, but logging in didn't");
    }
    return loggedIn;
  }

  static const _googleServerClientId = String.fromEnvironment(
    "GOOGLE_SERVER_CLIENT_ID",
  );

  // GoogleSignIn must be initialized once before it is used
  static Future<void>? _googleInit;

  // Signs in with a Google account, making a Trackster account the first time
  Future<User?> googleLogin() async {
    final googleSignIn = GoogleSignIn.instance;

    final GoogleSignInAccount account;
    try {
      await (_googleInit ??= googleSignIn.initialize(
        serverClientId: _googleServerClientId.isEmpty
            ? null
            : _googleServerClientId,
      ));
      // Always ask which account, rather than silently reusing the last one
      await googleSignIn.signOut().catchError((_) => null);
      account = await googleSignIn.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      // A configuration error means the app isn't registered with Google
      _googleInit = null;
      throw GoogleSignInNotConfiguredException();
    } on PlatformException {
      _googleInit = null;
      throw GoogleSignInNotConfiguredException();
    }

    final idToken = account.authentication.idToken;
    if (idToken == null) {
      // No server client ID, so Google gave no token for the API
      throw GoogleSignInNotConfiguredException();
    }

    final response = await http
        .post(
          Uri.parse("${baseUrl}User/GoogleLogin"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'id_token': idToken}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == HttpStatus.badRequest) {
      final message = _errorMessage(response);
      if (message == 'This account has been banned') {
        throw AccountBannedException();
      }
      if (message == "Google sign-in isn't set up on the server") {
        throw GoogleSignInNotConfiguredException();
      }
      throw UserInputException(message);
    }
    if (response.statusCode != HttpStatus.ok) {
      throw ApiException.fromResponse(response);
    }

    return _startSession(jsonDecode(response.body));
  }

  static String? _errorMessage(http.Response response) =>
      ApiException.fromResponse(response).serverMessage;

  Future<void> forgotPassword(String usernameOrEmail) async {
    final response = await http
        .post(
          Uri.parse("${baseUrl}User/ForgotPassword"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username_or_email': usernameOrEmail}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < HttpStatus.ok ||
        response.statusCode >= HttpStatus.multipleChoices) {
      throw ApiException.fromResponse(response);
    }
  }

  Future<void> resetPassword({
    required String usernameOrEmail,
    required String code,
    required String password,
    required String passwordRepeat,
  }) async {
    final response = await http
        .post(
          Uri.parse("${baseUrl}User/ResetPassword"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username_or_email': usernameOrEmail,
            'code': code,
            'password': password,
            'password_repeat': passwordRepeat,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == HttpStatus.badRequest) {
      throw UserInputException(_errorMessage(response));
    }
    if (response.statusCode < HttpStatus.ok ||
        response.statusCode >= HttpStatus.multipleChoices) {
      throw ApiException.fromResponse(response);
    }
  }
}

// An admin has banned the account, so it can't log in
class AccountBannedException implements Exception {}

// The session kept on the phone between starts: the username and the session token, never the password
class SavedSession {
  final String username;
  final String token;

  SavedSession(this.username, this.token);

  static const _usernameKey = 'session_username';
  static const _tokenKey = 'session_token';

  static Future<void> save(String username, String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usernameKey, username);
    await prefs.setString(_tokenKey, token);
  }

  static Future<SavedSession?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString(_usernameKey);
    final token = prefs.getString(_tokenKey);
    if (username == null || token == null) return null;
    return SavedSession(username, token);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_usernameKey);
    await prefs.remove(_tokenKey);
  }
}

class GoogleSignInNotConfiguredException implements Exception {}
