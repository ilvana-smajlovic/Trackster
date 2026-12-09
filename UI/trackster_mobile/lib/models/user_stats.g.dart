// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserStats _$UserStatsFromJson(Map<String, dynamic> json) => UserStats(
  total_minutes: (json['total_minutes'] as num?)?.toInt() ?? 0,
  movie_count: (json['movie_count'] as num?)?.toInt() ?? 0,
  tvshow_count: (json['tvshow_count'] as num?)?.toInt() ?? 0,
  top_genres:
      (json['top_genres'] as List<dynamic>?)
          ?.map((e) => GenreStat.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$UserStatsToJson(UserStats instance) => <String, dynamic>{
  'total_minutes': instance.total_minutes,
  'movie_count': instance.movie_count,
  'tvshow_count': instance.tvshow_count,
  'top_genres': instance.top_genres,
};

GenreStat _$GenreStatFromJson(Map<String, dynamic> json) => GenreStat(
  genre_name: json['genre_name'] as String? ?? '',
  title_count: (json['title_count'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$GenreStatToJson(GenreStat instance) => <String, dynamic>{
  'genre_name': instance.genre_name,
  'title_count': instance.title_count,
};
