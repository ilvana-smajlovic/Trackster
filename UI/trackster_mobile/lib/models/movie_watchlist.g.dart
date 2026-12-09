// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie_watchlist.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovieWatchlist _$MovieWatchlistFromJson(Map<String, dynamic> json) =>
    MovieWatchlist(
      watclist_movie_id: (json['watclist_movie_id'] as num?)?.toInt(),
      user: json['user'] == null
          ? null
          : User.fromJson(json['user'] as Map<String, dynamic>),
      user_id: (json['user_id'] as num?)?.toInt(),
      movie: json['movie'] == null
          ? null
          : Movie.fromJson(json['movie'] as Map<String, dynamic>),
      movie_id: (json['movie_id'] as num?)?.toInt(),
      watch_state: json['watch_state'] as String?,
      added_at: json['added_at'] == null
          ? null
          : DateTime.parse(json['added_at'] as String),
      isInWatchlist: json['isInWatchlist'] as bool?,
    );

Map<String, dynamic> _$MovieWatchlistToJson(MovieWatchlist instance) =>
    <String, dynamic>{
      'watclist_movie_id': instance.watclist_movie_id,
      'user': instance.user,
      'user_id': instance.user_id,
      'movie': instance.movie,
      'movie_id': instance.movie_id,
      'watch_state': instance.watch_state,
      'added_at': instance.added_at?.toIso8601String(),
      'isInWatchlist': instance.isInWatchlist,
    };
