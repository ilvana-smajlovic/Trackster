import 'package:trackster_mobile/models/constants.dart';

import 'dart:convert';

import 'package:trackster_mobile/models/show_watchlist.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:http/http.dart' as http;
import 'package:trackster_mobile/models/add_result_enum.dart';

class WatchlistTvShowProvider extends BaseProvider<TVShowWatchlist> {
  List<TVShowWatchlist> shows = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  WatchlistTvShowProvider() : super("WatchlistTVShow");

  @override
  TVShowWatchlist fromJson(data) {
    return TVShowWatchlist.fromJson(data);
  }

  Future<List<TVShowWatchlist>> getAllWatchlistShows() async {
    _isLoading = true;
    notifyListeners();
    String username = AuthProvider.username ?? "";
    try {
      var queryParams = {'username': username};
      var result = await getAll(
        subRoute: "$endpoint/GetList",
        queryParams: queryParams,
      );
      shows = result;
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  static const watchStates = [
    WatchStates.planning,
    WatchStates.watching,
    WatchStates.finished,
  ];

  Future<AddResult> addToWatchlist(int tvshowId) async {
    try {
      // Always refetch so the duplicate check uses the current user's list
      await getAllWatchlistShows();

      final alreadyAdded = shows.any((s) => s.tvshow_id == tvshowId);

      if (alreadyAdded) {
        return AddResult.alreadyExists;
      }

      final newWatchlistEntry = {
        "tvshow_id": tvshowId,
        "watch_state": WatchStates.planning,
      };

      await insert("$endpoint/Insert", newWatchlistEntry);

      await getAllWatchlistShows();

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

    for (final show in shows) {
      if (show.watchlist_tvshow_id == watchlistId) {
        show.watch_state = watchState;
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

    shows.removeWhere((s) => s.watchlist_tvshow_id == watchlistId);
    notifyListeners();
  }
}
