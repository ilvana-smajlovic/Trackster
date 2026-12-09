import 'package:trackster_mobile/models/constants.dart';

import 'dart:convert';

import 'package:trackster_mobile/models/movie_watchlist.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:http/http.dart' as http;
import 'package:trackster_mobile/models/add_result_enum.dart';

class WatchlistMovieProvider extends BaseProvider<MovieWatchlist> {
  List<MovieWatchlist> movies = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  WatchlistMovieProvider() : super("WatchlistMovie");

  @override
  MovieWatchlist fromJson(data) {
    return MovieWatchlist.fromJson(data);
  }

  Future<List<MovieWatchlist>> getAllWatchlistMovies() async {
    _isLoading = true;
    notifyListeners();
    String username = AuthProvider.username ?? "";
    try {
      var queryParams = {'username': username};
      var result = await getAll(
        subRoute: "$endpoint/GetList",
        queryParams: queryParams,
      );
      movies = result;
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Movies can only be planned or finished, never "Watching"
  static const watchStates = [WatchStates.planning, WatchStates.finished];

  Future<AddResult> addToWatchlist(int movieId) async {
    try {
      // Always refetch so the duplicate check uses the current user's list
      await getAllWatchlistMovies();

      final alreadyAdded = movies.any((m) => m.movie_id == movieId);

      if (alreadyAdded) {
        return AddResult.alreadyExists;
      }

      final newMovie = {
        "movie_id": movieId,
        "watch_state": WatchStates.planning,
      };

      await insert("$endpoint/Insert", newMovie);

      await getAllWatchlistMovies();

      notifyListeners();

      return AddResult.added;
    } catch (e) {
      return AddResult.error;
    }
  }

  Future<void> changeState(int watchlistId, String watchState) async {
    final response = await http.put(
      Uri.parse("$baseUrl$endpoint/ChangeState/$watchlistId"),
      headers: createHeaders(),
      body: jsonEncode({'watch_state': watchState}),
    );
    isValidResponse(response);

    for (final movie in movies) {
      if (movie.watclist_movie_id == watchlistId) {
        movie.watch_state = watchState;
      }
    }
    notifyListeners();
  }

  Future<void> removeFromWatchlist(int watchlistId) async {
    final response = await http.delete(
      Uri.parse("$baseUrl$endpoint/Remove/$watchlistId"),
      headers: createHeaders(),
    );
    isValidResponse(response);

    movies.removeWhere((m) => m.watclist_movie_id == watchlistId);
    notifyListeners();
  }
}
