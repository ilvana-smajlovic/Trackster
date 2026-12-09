// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'news.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

News _$NewsFromJson(Map<String, dynamic> json) => News(
  news_id: (json['news_id'] as num?)?.toInt(),
  title: json['title'] as String? ?? '',
  summary: json['summary'] as String? ?? '',
  title_bs: json['title_bs'] as String?,
  summary_bs: json['summary_bs'] as String?,
  url: json['url'] as String? ?? '',
  image_url: json['image_url'] as String?,
  source: json['source'] as String? ?? '',
  published_at: json['published_at'] == null
      ? null
      : DateTime.parse(json['published_at'] as String),
);

Map<String, dynamic> _$NewsToJson(News instance) => <String, dynamic>{
  'news_id': instance.news_id,
  'title': instance.title,
  'summary': instance.summary,
  'title_bs': instance.title_bs,
  'summary_bs': instance.summary_bs,
  'url': instance.url,
  'image_url': instance.image_url,
  'source': instance.source,
  'published_at': instance.published_at?.toIso8601String(),
};
