import 'package:json_annotation/json_annotation.dart';

part 'role.g.dart';

@JsonSerializable()
class Role {
  @JsonKey(name: 'crew_role_id')
  int? role_id;

  @JsonKey(name: 'crew_role_name')
  String? role_name;

  Role({this.role_id, this.role_name});

  factory Role.fromJson(Map<String, dynamic> json) => _$RoleFromJson(json);
  Map<String, dynamic> toJson() => _$RoleToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Role &&
          runtimeType == other.runtimeType &&
          role_id == other.role_id;

  @override
  int get hashCode => role_id.hashCode;
}
