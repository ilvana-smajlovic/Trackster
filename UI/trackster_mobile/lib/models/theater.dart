import 'package:json_annotation/json_annotation.dart';

part 'theater.g.dart';

@JsonSerializable()
class Theater {
  String place_id;
  String name;
  String address;
  double latitude;
  double longitude;

  Theater({
    this.place_id = '',
    this.name = '',
    this.address = '',
    this.latitude = 0,
    this.longitude = 0,
  });

  factory Theater.fromJson(Map<String, dynamic> json) =>
      _$TheaterFromJson(json);
  Map<String, dynamic> toJson() => _$TheaterToJson(this);
}
