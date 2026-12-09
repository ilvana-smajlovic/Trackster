// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Role _$RoleFromJson(Map<String, dynamic> json) => Role(
  role_id: (json['crew_role_id'] as num?)?.toInt(),
  role_name: json['crew_role_name'] as String?,
);

Map<String, dynamic> _$RoleToJson(Role instance) => <String, dynamic>{
  'crew_role_id': instance.role_id,
  'crew_role_name': instance.role_name,
};
