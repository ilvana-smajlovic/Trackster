// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
  user_id: (json['user_id'] as num?)?.toInt(),
  username: json['username'] as String?,
  email: json['email'] as String?,
  bio: json['bio'] as String?,
  password_hash: json['password_hash'] as String?,
  password_salt: json['password_salt'] as String?,
  profile_picture: json['profile_picture'] as String?,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  role_id: (json['role_id'] as num?)?.toInt(),
  user_roles: (json['user_roles'] as List<dynamic>?)
      ?.map((e) => UserRole.fromJson(e as Map<String, dynamic>))
      .toList(),
  status: json['status'] as bool?,
  birth_date: json['birth_date'] == null
      ? null
      : DateTime.parse(json['birth_date'] as String),
  gender_id: (json['gender_id'] as num?)?.toInt(),
  gender: json['gender'] == null
      ? null
      : Gender.fromJson(json['gender'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'user_id': instance.user_id,
  'username': instance.username,
  'email': instance.email,
  'password_hash': instance.password_hash,
  'password_salt': instance.password_salt,
  'bio': instance.bio,
  'profile_picture': instance.profile_picture,
  'created_at': instance.created_at?.toIso8601String(),
  'role_id': instance.role_id,
  'user_roles': instance.user_roles?.map((e) => e.toJson()).toList(),
  'status': instance.status,
  'birth_date': instance.birth_date?.toIso8601String(),
  'gender_id': instance.gender_id,
  'gender': instance.gender?.toJson(),
};
