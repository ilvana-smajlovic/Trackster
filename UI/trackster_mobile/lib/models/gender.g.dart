// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gender.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Gender _$GenderFromJson(Map<String, dynamic> json) => Gender(
  gender_id: (json['gender_id'] as num?)?.toInt(),
  gender_name: json['gender_name'] as String?,
);

Map<String, dynamic> _$GenderToJson(Gender instance) => <String, dynamic>{
  'gender_id': instance.gender_id,
  'gender_name': instance.gender_name,
};
