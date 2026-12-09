import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:trackster_mobile/models/user_follow.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class UserFollowProvider extends BaseProvider<UserFollowLists> {
  UserFollowProvider() : super("UserFollow");

  @override
  UserFollowLists fromJson(data) {
    return UserFollowLists.fromJson(data);
  }

  Future<UserFollowLists> getMyFollows() async {
    final all = UserFollowLists(followers: [], following: []);
    for (var page = 0; ; page++) {
      final uri = Uri.parse("${baseUrl}UserFollow/GetMyFollows").replace(
        queryParameters: {
          'page': '$page',
          'page_size': '${BaseProvider.maxPageSize}',
        },
      );
      final response = await http.get(uri, headers: createHeaders());
      isValidResponse(response);
      final lists = fromJson(jsonDecode(response.body));
      all
        ..followers.addAll(lists.followers)
        ..following.addAll(lists.following)
        ..followers_total = lists.followers_total
        ..following_total = lists.following_total;
      final done =
          all.followers.length >= lists.followers_total &&
          all.following.length >= lists.following_total;
      if (done || (lists.followers.isEmpty && lists.following.isEmpty)) {
        return all;
      }
    }
  }

  // Listeners reload so the counts and lists show the new follow
  Future<FollowResult> followUser(int userId) async {
    final response = await http.post(
      Uri.parse("${baseUrl}UserFollow/Follow/$userId"),
      headers: createHeaders(),
    );
    isValidResponse(response);
    notifyListeners();

    return FollowResult.fromJson(jsonDecode(response.body));
  }

  // Listeners reload so the counts and lists drop them
  Future<void> unfollowUser(int userId) async {
    final response = await http.delete(
      Uri.parse("${baseUrl}UserFollow/Unfollow/$userId"),
      headers: createHeaders(),
    );
    isValidResponse(response);
    notifyListeners();
  }
}
