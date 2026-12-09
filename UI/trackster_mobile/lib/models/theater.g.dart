// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theater.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Theater _$TheaterFromJson(Map<String, dynamic> json) => Theater(
  place_id: json['place_id'] as String? ?? '',
  name: json['name'] as String? ?? '',
  address: json['address'] as String? ?? '',
  latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
  longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$TheaterToJson(Theater instance) => <String, dynamic>{
  'place_id': instance.place_id,
  'name': instance.name,
  'address': instance.address,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};
