// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaStatus _$MediaStatusFromJson(Map<String, dynamic> json) => MediaStatus(
  media_status_id: (json['media_status_id'] as num?)?.toInt(),
  status_name: json['status_name'] as String?,
);

Map<String, dynamic> _$MediaStatusToJson(MediaStatus instance) =>
    <String, dynamic>{
      'media_status_id': instance.media_status_id,
      'status_name': instance.status_name,
    };
