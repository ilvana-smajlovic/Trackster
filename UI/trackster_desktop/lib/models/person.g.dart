// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Person _$PersonFromJson(Map<String, dynamic> json) => Person(
  person_id: (json['person_id'] as num?)?.toInt(),
  name: json['name'] as String?,
  last_name: json['last_name'] as String?,
  biography: json['biography'] as String?,
  birthday: json['birthday'] == null
      ? null
      : DateTime.parse(json['birthday'] as String),
  picture: json['picture'] as String?,
  gender_id: (json['gender_id'] as num?)?.toInt(),
  gender: json['gender'] == null
      ? null
      : Gender.fromJson(json['gender'] as Map<String, dynamic>),
  is_deleted: json['is_deleted'] as bool?,
);

Map<String, dynamic> _$PersonToJson(Person instance) => <String, dynamic>{
  'person_id': instance.person_id,
  'name': instance.name,
  'last_name': instance.last_name,
  'birthday': instance.birthday?.toIso8601String(),
  'biography': instance.biography,
  'picture': instance.picture,
  'gender_id': instance.gender_id,
  'gender': instance.gender,
  'is_deleted': instance.is_deleted,
};
