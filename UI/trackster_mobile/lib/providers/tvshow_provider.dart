import 'package:trackster_mobile/models/tvshow.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class TvShowProvider extends BaseProvider<TVShow> {
  TvShowProvider() : super("TVShow");

  @override
  TVShow fromJson(data) {
    return TVShow.fromJson(data);
  }

  // The show entry of one title: one item if the title is a TV show, none otherwise
  Future<List<TVShow>> getForMedia(int mediaId) {
    return getAll(
      subRoute: "TVShow/GetList",
      queryParams: {'media_id': '$mediaId'},
    );
  }
}
