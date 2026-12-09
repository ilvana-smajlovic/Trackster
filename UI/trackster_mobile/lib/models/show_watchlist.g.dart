// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'show_watchlist.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TVShowWatchlist _$TVShowWatchlistFromJson(Map<String, dynamic> json) =>
    TVShowWatchlist(
      watchlist_tvshow_id: (json['watchlist_tvshow_id'] as num?)?.toInt(),
      user: json['user'] == null
          ? null
          : User.fromJson(json['user'] as Map<String, dynamic>),
      user_id: (json['user_id'] as num?)?.toInt(),
      tvshow: json['tvshow'] == null
          ? null
          : TVShow.fromJson(json['tvshow'] as Map<String, dynamic>),
      tvshow_id: (json['tvshow_id'] as num?)?.toInt(),
      watch_state: json['watch_state'] as String?,
      added_at: json['added_at'] == null
          ? null
          : DateTime.parse(json['added_at'] as String),
      isInWatchlist: json['isInWatchlist'] as bool?,
    );

Map<String, dynamic> _$TVShowWatchlistToJson(TVShowWatchlist instance) =>
    <String, dynamic>{
      'watchlist_tvshow_id': instance.watchlist_tvshow_id,
      'user': instance.user,
      'user_id': instance.user_id,
      'tvshow': instance.tvshow,
      'tvshow_id': instance.tvshow_id,
      'watch_state': instance.watch_state,
      'added_at': instance.added_at?.toIso8601String(),
      'isInWatchlist': instance.isInWatchlist,
    };
