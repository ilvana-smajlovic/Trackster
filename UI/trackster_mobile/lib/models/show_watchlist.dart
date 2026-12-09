import 'package:json_annotation/json_annotation.dart';
import 'package:trackster_mobile/models/tvshow.dart';
import 'package:trackster_mobile/models/user.dart';

part 'show_watchlist.g.dart';

@JsonSerializable()
class TVShowWatchlist {
  int? watchlist_tvshow_id;
  User? user;
  int? user_id;
  TVShow? tvshow;
  int? tvshow_id;
  String? watch_state;
  DateTime? added_at;
  bool? isInWatchlist;

  TVShowWatchlist({
    this.watchlist_tvshow_id,
    this.user,
    this.user_id,
    this.tvshow,
    this.tvshow_id,
    this.watch_state,
    this.added_at,
    this.isInWatchlist,
  });

  @override
  String toString() {
    return 'TVShowWatchlist(watchlist_tvshow_id: $watchlist_tvshow_id, user: $user, user_id: $user_id, tvshow: $tvshow, tvshow_id: $tvshow_id, watch_state: $watch_state, added_at: $added_at,  isInWatchlist: $isInWatchlist)';
  }

  factory TVShowWatchlist.fromJson(Map<String, dynamic> json) =>
      _$TVShowWatchlistFromJson(json);
  Map<String, dynamic> toJson() => _$TVShowWatchlistToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TVShowWatchlist &&
          runtimeType == other.runtimeType &&
          watchlist_tvshow_id == other.watchlist_tvshow_id;

  @override
  int get hashCode => watchlist_tvshow_id.hashCode;
}
