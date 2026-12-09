import 'package:json_annotation/json_annotation.dart';

part 'media_status.g.dart';

// Reference data: a title's status, e.g. Released or Upcoming (MediaStatuses table)
@JsonSerializable()
class MediaStatus {
  int? media_status_id;
  String? status_name;

  MediaStatus({this.media_status_id, this.status_name});

  factory MediaStatus.fromJson(Map<String, dynamic> json) =>
      _$MediaStatusFromJson(json);
  Map<String, dynamic> toJson() => _$MediaStatusToJson(this);
}
