import 'package:json_annotation/json_annotation.dart';

part 'user_stats.g.dart';

@JsonSerializable()
class UserStats {
  int total_minutes;
  int movie_count;
  int tvshow_count;
  List<GenreStat> top_genres;

  UserStats({
    this.total_minutes = 0,
    this.movie_count = 0,
    this.tvshow_count = 0,
    this.top_genres = const [],
  });

  factory UserStats.fromJson(Map<String, dynamic> json) =>
      _$UserStatsFromJson(json);
  Map<String, dynamic> toJson() => _$UserStatsToJson(this);
}

@JsonSerializable()
class GenreStat {
  String genre_name;
  int title_count;

  GenreStat({this.genre_name = '', this.title_count = 0});

  factory GenreStat.fromJson(Map<String, dynamic> json) =>
      _$GenreStatFromJson(json);
  Map<String, dynamic> toJson() => _$GenreStatToJson(this);
}
