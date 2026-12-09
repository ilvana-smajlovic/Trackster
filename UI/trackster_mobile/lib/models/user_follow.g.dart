// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_follow.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserFollowLists _$UserFollowListsFromJson(Map<String, dynamic> json) =>
    UserFollowLists(
      followers:
          (json['followers'] as List<dynamic>?)
              ?.map((e) => FollowUser.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      following:
          (json['following'] as List<dynamic>?)
              ?.map((e) => FollowUser.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      followers_total: (json['followers_total'] as num?)?.toInt() ?? 0,
      following_total: (json['following_total'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$UserFollowListsToJson(UserFollowLists instance) =>
    <String, dynamic>{
      'followers': instance.followers,
      'following': instance.following,
      'followers_total': instance.followers_total,
      'following_total': instance.following_total,
    };

FollowResult _$FollowResultFromJson(Map<String, dynamic> json) => FollowResult(
  user: FollowUser.fromJson(json['user'] as Map<String, dynamic>),
  already_following: json['already_following'] as bool? ?? false,
);

Map<String, dynamic> _$FollowResultToJson(FollowResult instance) =>
    <String, dynamic>{
      'user': instance.user,
      'already_following': instance.already_following,
    };

FollowUser _$FollowUserFromJson(Map<String, dynamic> json) => FollowUser(
  user_id: (json['user_id'] as num?)?.toInt(),
  username: json['username'] as String? ?? '',
  profile_picture: json['profile_picture'] as String?,
  follower_count: (json['follower_count'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$FollowUserToJson(FollowUser instance) =>
    <String, dynamic>{
      'user_id': instance.user_id,
      'username': instance.username,
      'profile_picture': instance.profile_picture,
      'follower_count': instance.follower_count,
    };
