import 'package:trackster_mobile/models/language.dart';
import 'package:trackster_mobile/models/streaming_service.dart';
import 'package:json_annotation/json_annotation.dart';

part 'media.g.dart';

@JsonSerializable()
class Media {
  int? media_id;
  String? title;
  String? description;
  DateTime? release_date;
  int? media_status_id;
  double? rating;
  String? picture;
  String? backdrop;
  int? language_id;
  Language? language;
  int? streaming_service_id;
  StreamingService? streaming_service;
  String? trailerUrl;
  String? state_machine;

  Media({
    this.media_id,
    this.title,
    this.description,
    this.release_date,
    this.media_status_id,
    this.rating,
    this.picture,
    this.backdrop,
    this.language,
    this.language_id,
    this.streaming_service_id,
    this.streaming_service,
    this.trailerUrl,
    this.state_machine,
  });

  factory Media.fromJson(Map<String, dynamic> json) => _$MediaFromJson(json);
  Map<String, dynamic> toJson() => _$MediaToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Media &&
          runtimeType == other.runtimeType &&
          media_id == other.media_id;

  @override
  int get hashCode => media_id.hashCode;
}
