import 'package:json_annotation/json_annotation.dart';

part 'user_follow.g.dart';

@JsonSerializable()
class UserFollowLists {
  List<FollowUser> followers;
  List<FollowUser> following;
  int followers_total;
  int following_total;

  UserFollowLists({
    this.followers = const [],
    this.following = const [],
    this.followers_total = 0,
    this.following_total = 0,
  });

  factory UserFollowLists.fromJson(Map<String, dynamic> json) =>
      _$UserFollowListsFromJson(json);
  Map<String, dynamic> toJson() => _$UserFollowListsToJson(this);
}

@JsonSerializable()
class FollowResult {
  FollowUser user;
  bool already_following;

  FollowResult({required this.user, this.already_following = false});

  factory FollowResult.fromJson(Map<String, dynamic> json) =>
      _$FollowResultFromJson(json);
  Map<String, dynamic> toJson() => _$FollowResultToJson(this);
}

@JsonSerializable()
class FollowUser {
  int? user_id;
  String username;
  String? profile_picture;
  int follower_count;

  FollowUser({
    this.user_id,
    this.username = '',
    this.profile_picture,
    this.follower_count = 0,
  });

  factory FollowUser.fromJson(Map<String, dynamic> json) =>
      _$FollowUserFromJson(json);
  Map<String, dynamic> toJson() => _$FollowUserToJson(this);
}
