// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_role.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRole _$UserRoleFromJson(Map<String, dynamic> json) => UserRole(
  user_role_id: (json['user_role_id'] as num?)?.toInt(),
  user: json['user'] as String?,
  user_id: (json['user_id'] as num?)?.toInt(),
  role: json['role'] == null
      ? null
      : Role.fromJson(json['role'] as Map<String, dynamic>),
  role_id: (json['role_id'] as num?)?.toInt(),
  changed_at: json['changed_at'] == null
      ? null
      : DateTime.parse(json['changed_at'] as String),
);

Map<String, dynamic> _$UserRoleToJson(UserRole instance) => <String, dynamic>{
  'user_role_id': instance.user_role_id,
  'user': instance.user,
  'user_id': instance.user_id,
  'role': instance.role?.toJson(),
  'role_id': instance.role_id,
  'changed_at': instance.changed_at?.toIso8601String(),
};
