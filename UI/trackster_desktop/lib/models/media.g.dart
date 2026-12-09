// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Media _$MediaFromJson(Map<String, dynamic> json) => Media(
  media_id: (json['media_id'] as num?)?.toInt(),
  title: json['title'] as String?,
  description: json['description'] as String?,
  release_date: json['release_date'] == null
      ? null
      : DateTime.parse(json['release_date'] as String),
  media_status_id: (json['media_status_id'] as num?)?.toInt(),
  media_status: json['media_status'] == null
      ? null
      : MediaStatus.fromJson(json['media_status'] as Map<String, dynamic>),
  rating: (json['rating'] as num?)?.toDouble(),
  picture: json['picture'] as String?,
  backdrop: json['backdrop'] as String?,
  language: json['language'] == null
      ? null
      : Language.fromJson(json['language'] as Map<String, dynamic>),
  language_id: (json['language_id'] as num?)?.toInt(),
  streaming_service_id: (json['streaming_service_id'] as num?)?.toInt(),
  streaming_service: json['streaming_service'] == null
      ? null
      : StreamingService.fromJson(
          json['streaming_service'] as Map<String, dynamic>,
        ),
  trailerUrl: json['trailerUrl'] as String?,
  state_machine: json['state_machine'] as String?,
  is_deleted: json['is_deleted'] as bool?,
);

Map<String, dynamic> _$MediaToJson(Media instance) => <String, dynamic>{
  'media_id': instance.media_id,
  'title': instance.title,
  'description': instance.description,
  'release_date': instance.release_date?.toIso8601String(),
  'media_status_id': instance.media_status_id,
  'media_status': instance.media_status,
  'rating': instance.rating,
  'picture': instance.picture,
  'backdrop': instance.backdrop,
  'language_id': instance.language_id,
  'language': instance.language,
  'streaming_service_id': instance.streaming_service_id,
  'streaming_service': instance.streaming_service,
  'trailerUrl': instance.trailerUrl,
  'state_machine': instance.state_machine,
  'is_deleted': instance.is_deleted,
};
