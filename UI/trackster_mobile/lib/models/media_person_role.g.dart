// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_person_role.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaPersonRole _$MediaPersonRoleFromJson(Map<String, dynamic> json) =>
    MediaPersonRole(
      mediapersonrole_id: (json['mediapersonrole_id'] as num?)?.toInt(),
      person_id: (json['person_id'] as num?)?.toInt(),
      person: json['person'] == null
          ? null
          : Person.fromJson(json['person'] as Map<String, dynamic>),
      media_id: (json['media_id'] as num?)?.toInt(),
      media: json['media'] == null
          ? null
          : Media.fromJson(json['media'] as Map<String, dynamic>),
      crew_role: json['crew_role'] == null
          ? null
          : Role.fromJson(json['crew_role'] as Map<String, dynamic>),
      crew_role_id: (json['crew_role_id'] as num?)?.toInt(),
      character_name: json['character_name'] as String?,
    );

Map<String, dynamic> _$MediaPersonRoleToJson(MediaPersonRole instance) =>
    <String, dynamic>{
      'mediapersonrole_id': instance.mediapersonrole_id,
      'person_id': instance.person_id,
      'person': instance.person,
      'media_id': instance.media_id,
      'media': instance.media,
      'crew_role': instance.crew_role,
      'crew_role_id': instance.crew_role_id,
      'character_name': instance.character_name,
    };
