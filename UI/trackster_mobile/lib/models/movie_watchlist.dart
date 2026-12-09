import 'package:json_annotation/json_annotation.dart';
import 'package:trackster_mobile/models/movie.dart';
import 'package:trackster_mobile/models/user.dart';

part 'movie_watchlist.g.dart';

@JsonSerializable()
class MovieWatchlist {
  int? watclist_movie_id;
  User? user;
  int? user_id;
  Movie? movie;
  int? movie_id;
  String? watch_state;
  DateTime? added_at;
  bool? isInWatchlist;

  MovieWatchlist({
    this.watclist_movie_id,
    this.user,
    this.user_id,
    this.movie,
    this.movie_id,
    this.watch_state,
    this.added_at,
    this.isInWatchlist,
  });

  @override
  String toString() {
    return 'MovieWatchlist(watclist_movie_id: $watclist_movie_id, user: $user, user_id: $user_id, movie: $movie, movie_id: $movie_id, watch_state: $watch_state, added_at: $added_at, isInWatchlist: $isInWatchlist)';
  }

  factory MovieWatchlist.fromJson(Map<String, dynamic> json) =>
      _$MovieWatchlistFromJson(json);
  Map<String, dynamic> toJson() => _$MovieWatchlistToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MovieWatchlist &&
          runtimeType == other.runtimeType &&
          watclist_movie_id == other.watclist_movie_id;

  @override
  int get hashCode => watclist_movie_id.hashCode;
}
