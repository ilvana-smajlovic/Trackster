import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:trackster_mobile/models/user_stats.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class UserStatsProvider extends BaseProvider<UserStats> {
  UserStatsProvider() : super("UserStats");

  @override
  UserStats fromJson(data) {
    return UserStats.fromJson(data);
  }

  // The API works out the user from the login, so no username is sent
  Future<UserStats> getMyStats() async {
    final response = await http.get(
      Uri.parse("${baseUrl}UserStats/GetMyStats"),
      headers: createHeaders(),
    );
    isValidResponse(response);

    return fromJson(jsonDecode(response.body));
  }
}
