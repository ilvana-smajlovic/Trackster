import 'package:json_annotation/json_annotation.dart';
import 'package:trackster_mobile/models/genre.dart';
import 'package:trackster_mobile/models/media.dart';

part 'genre_media.g.dart';

@JsonSerializable()
class GenreMedia {
  int? genremedia_id;
  int? genre_id;
  Genre? genre;
  int? media_id;
  Media? media;

  GenreMedia({
    this.genremedia_id,
    this.genre_id,
    this.genre,
    this.media_id,
    this.media,
  });

  factory GenreMedia.fromJson(Map<String, dynamic> json) =>
      _$GenreMediaFromJson(json);
  Map<String, dynamic> toJson() => _$GenreMediaToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GenreMedia &&
          runtimeType == other.runtimeType &&
          genremedia_id == other.genremedia_id;

  @override
  int get hashCode => genremedia_id.hashCode;
}
