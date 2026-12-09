// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'genre_media.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GenreMedia _$GenreMediaFromJson(Map<String, dynamic> json) => GenreMedia(
  genremedia_id: (json['genremedia_id'] as num?)?.toInt(),
  genre_id: (json['genre_id'] as num?)?.toInt(),
  genre: json['genre'] == null
      ? null
      : Genre.fromJson(json['genre'] as Map<String, dynamic>),
  media_id: (json['media_id'] as num?)?.toInt(),
  media: json['media'] == null
      ? null
      : Media.fromJson(json['media'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GenreMediaToJson(GenreMedia instance) =>
    <String, dynamic>{
      'genremedia_id': instance.genremedia_id,
      'genre_id': instance.genre_id,
      'genre': instance.genre,
      'media_id': instance.media_id,
      'media': instance.media,
    };
