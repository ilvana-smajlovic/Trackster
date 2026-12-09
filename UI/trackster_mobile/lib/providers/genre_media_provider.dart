import 'package:trackster_mobile/models/genre_media.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class GenreMediaProvider extends BaseProvider<GenreMedia> {
  GenreMediaProvider() : super("GenreMedia");

  @override
  GenreMedia fromJson(data) => GenreMedia.fromJson(data);

  Future<List<GenreMedia>> getGenreMedia(int mediaId) => getAll(
    subRoute: "GenreMedia/GetList",
    queryParams: {'media_id': '$mediaId'},
  );
}
