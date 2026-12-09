import 'package:json_annotation/json_annotation.dart';
import 'package:trackster_mobile/models/role.dart';

part 'user_role.g.dart';

@JsonSerializable(explicitToJson: true)
class UserRole {
  int? user_role_id;
  String? user;
  int? user_id;
  Role? role;
  int? role_id;
  DateTime? changed_at;

  UserRole({
    this.user_role_id,
    this.user,
    this.user_id,
    this.role,
    this.role_id,
    this.changed_at,
  });

  factory UserRole.fromJson(Map<String, dynamic> json) =>
      _$UserRoleFromJson(json);
  Map<String, dynamic> toJson() => _$UserRoleToJson(this);
}
