import 'package:json_annotation/json_annotation.dart';

part 'gender.g.dart';

// Reference data from the API's Genders table (Female, Male, Other)
@JsonSerializable()
class Gender {
  int? gender_id;
  String? gender_name;

  Gender({this.gender_id, this.gender_name});

  factory Gender.fromJson(Map<String, dynamic> json) => _$GenderFromJson(json);
  Map<String, dynamic> toJson() => _$GenderToJson(this);
}
