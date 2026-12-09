// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Review _$ReviewFromJson(Map<String, dynamic> json) => Review(
  review_id: (json['review_id'] as num?)?.toInt(),
  user: json['user'] == null
      ? null
      : User.fromJson(json['user'] as Map<String, dynamic>),
  media: json['media'] == null
      ? null
      : Media.fromJson(json['media'] as Map<String, dynamic>),
  rating: (json['rating'] as num?)?.toInt(),
  review_text: json['review_text'] as String?,
  review_status_id: (json['review_status_id'] as num?)?.toInt(),
  rejection_reason: json['rejection_reason'] as String?,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  like_count: (json['like_count'] as num?)?.toInt(),
  dislike_count: (json['dislike_count'] as num?)?.toInt(),
  user_reaction: json['user_reaction'] as bool?,
);

Map<String, dynamic> _$ReviewToJson(Review instance) => <String, dynamic>{
  'review_id': instance.review_id,
  'user': instance.user,
  'media': instance.media,
  'rating': instance.rating,
  'review_text': instance.review_text,
  'review_status_id': instance.review_status_id,
  'rejection_reason': instance.rejection_reason,
  'created_at': instance.created_at?.toIso8601String(),
  'like_count': instance.like_count,
  'dislike_count': instance.dislike_count,
  'user_reaction': instance.user_reaction,
};
