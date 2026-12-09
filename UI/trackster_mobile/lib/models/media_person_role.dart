import 'package:json_annotation/json_annotation.dart';
import 'package:trackster_mobile/models/media.dart';
import 'package:trackster_mobile/models/person.dart';
import 'package:trackster_mobile/models/role.dart';

part 'media_person_role.g.dart';

@JsonSerializable()
class MediaPersonRole {
  int? mediapersonrole_id;
  int? person_id;
  Person? person;
  int? media_id;
  Media? media;
  Role? crew_role;
  int? crew_role_id;
  String? character_name;

  MediaPersonRole({
    this.mediapersonrole_id,
    this.person_id,
    this.person,
    this.media_id,
    this.media,
    this.crew_role,
    this.crew_role_id,
    this.character_name,
  });

  factory MediaPersonRole.fromJson(Map<String, dynamic> json) =>
      _$MediaPersonRoleFromJson(json);
  Map<String, dynamic> toJson() => _$MediaPersonRoleToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaPersonRole &&
          runtimeType == other.runtimeType &&
          mediapersonrole_id == other.mediapersonrole_id;

  @override
  int get hashCode => mediapersonrole_id.hashCode;
}
