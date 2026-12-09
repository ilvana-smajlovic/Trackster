import 'package:trackster_mobile/models/movie.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class MovieProvider extends BaseProvider<Movie> {
  MovieProvider() : super("Movie");

  @override
  Movie fromJson(data) {
    return Movie.fromJson(data);
  }

  // The movie entry of one title: one item if the title is a movie, none otherwise
  Future<List<Movie>> getForMedia(int mediaId) {
    return getAll(
      subRoute: "Movie/GetList",
      queryParams: {'media_id': '$mediaId'},
    );
  }
}
