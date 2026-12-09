import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:trackster_mobile/models/add_result_enum.dart';
import 'package:trackster_mobile/models/media.dart';
import 'package:trackster_mobile/models/user_favorites.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class FavoritesProvider extends BaseProvider<UserFavorite> {
  List<UserFavorite> favorites = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  FavoritesProvider() : super("UserFavorites");

  @override
  UserFavorite fromJson(data) => UserFavorite.fromJson(data);

  Future<List<UserFavorite>> getAllFavorites() async {
    _isLoading = true;
    notifyListeners();
    try {
      favorites = await getAll(subRoute: "$endpoint/GetList");
      return favorites;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Usernames of other users who also favorited each of my favorites, by title
  Future<Map<int, List<String>>> getOtherUsersByMedia() async {
    final response = await http.get(
      Uri.parse("$baseUrl$endpoint/AlsoFavorited"),
      headers: createHeaders(),
    );
    isValidResponse(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return {
      for (final entry in data.entries)
        int.parse(entry.key): (entry.value as List).cast<String>(),
    };
  }

  Future<AddResult> addToFavorites(int mediaId) async {
    try {
      // Refetched, so the duplicate check sees the current list
      await getAllFavorites();
      if (favorites.any((f) => f.media?.media_id == mediaId)) {
        return AddResult.alreadyExists;
      }

      await insert("$endpoint/Insert", {'media_id': mediaId});
      favorites.add(
        UserFavorite(
          user_id: AuthProvider.user?.user_id,
          media: Media(media_id: mediaId),
          added_at: DateTime.now(),
        ),
      );
      notifyListeners();
      return AddResult.added;
    } on Exception {
      return AddResult.error;
    }
  }

  Future<void> removeFromFavorites(int mediaId) async {
    final response = await http.delete(
      Uri.parse("$baseUrl$endpoint/RemoveByMedia/$mediaId"),
      headers: createHeaders(),
    );
    isValidResponse(response);
    favorites.removeWhere((f) => f.media?.media_id == mediaId);
    notifyListeners();
  }
}
