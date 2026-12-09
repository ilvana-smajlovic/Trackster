import 'dart:io' show HttpStatus;
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:http/http.dart' as http;

import '../models/user.dart';
import '../models/gender.dart';

class UserInputException extends ApiException {
  UserInputException(String? message) : super(400, message);

  String? get message => serverMessage;
}

class UserProvider extends BaseProvider<User> {
  List<User> users = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  UserProvider() : super("User");

  @override
  User fromJson(data) {
    return User.fromJson(data);
  }

  // Saves the whole profile: what isn't changing is sent as it is
  Future<User> updateMyProfile({
    required String username,
    required String email,
    required String bio,
    DateTime? birthDate,
    int? genderId,
  }) async {
    final response = await http.put(
      Uri.parse("$baseUrl$endpoint/UpdateMyProfile"),
      headers: createHeaders(),
      body: jsonEncode({
        'username': username,
        'email': email,
        'bio': bio,
        // A calendar date, with no time zone
        'birth_date': birthDate == null
            ? null
            : "${birthDate.year.toString().padLeft(4, '0')}-"
                  "${birthDate.month.toString().padLeft(2, '0')}-"
                  "${birthDate.day.toString().padLeft(2, '0')}",
        'gender_id': genderId,
      }),
    );

    final user = _readUser(response);
    // The username is shown and saved with the session, so it stays in step
    AuthProvider.username = user.username;
    AuthProvider.user = user;
    // ...and so does the saved session, or the next start would sign out
    final token = AuthProvider.token;
    if (user.username != null &&
        token != null &&
        await SavedSession.load() != null) {
      await SavedSession.save(user.username!, token);
    }
    return user;
  }

  Future<void> changeMyPassword({
    required String currentPassword,
    required String password,
    required String passwordRepeat,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl$endpoint/ChangeMyPassword"),
      headers: createHeaders(),
      body: jsonEncode({
        'current_password': currentPassword,
        'password': password,
        'password_repeat': passwordRepeat,
      }),
    );

    _readUser(response);
    // The server ended every session
    await AuthProvider().renewSession(password);
  }

  // Only checks the current password, so the new one can be asked for next
  Future<void> verifyMyPassword(String currentPassword) async {
    final response = await http.post(
      Uri.parse("$baseUrl$endpoint/VerifyMyPassword"),
      headers: createHeaders(),
      body: jsonEncode({'current_password': currentPassword}),
    );

    _check(response);
  }

  Future<User> updateMyPicture(Uint8List picture) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl$endpoint/UpdateMyPicture"),
    );
    request.headers['Authorization'] = createHeaders()['Authorization']!;
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        picture,
        filename: 'picture',
        contentType: imageMediaType(picture),
      ),
    );

    final response = await http.Response.fromStream(await request.send());

    final user = _readUser(response);
    AuthProvider.user = user;
    return user;
  }

  // The genders a user can pick in their profile (the API's Genders list)
  Future<List<Gender>> getGenders() async {
    final response = await http.get(
      Uri.parse("${baseUrl}Gender/GetList"),
      headers: createHeaders(),
    );
    isValidResponse(response);
    final data = jsonDecode(response.body);
    return [
      for (final item in data['resultList'] as List)
        Gender.fromJson(item as Map<String, dynamic>),
    ];
  }

  User _readUser(http.Response response) {
    _check(response);
    return User.fromJson(jsonDecode(response.body));
  }

  // Like isValidResponse, but a rejected input
  void _check(http.Response response) {
    if (response.statusCode == HttpStatus.badRequest) {
      throw UserInputException(
        ApiException.fromResponse(response).serverMessage,
      );
    }
    isValidResponse(response);
  }

  Future<User?> getUserById(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      var uri = Uri.parse("$baseUrl$endpoint/GetById/$id");
      var response = await http.get(uri, headers: createHeaders());
      isValidResponse(response);

      User user = User.fromJson(jsonDecode(response.body));
      _isLoading = false;
      notifyListeners();
      return user;
    } catch (e) {
      // Null tells the screen the user couldn't be loaded
      debugPrint("Couldn't load user $id: $e");
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }
}
