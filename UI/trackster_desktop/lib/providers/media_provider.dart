import 'package:trackster_desktop/models/media.dart';
import 'package:trackster_desktop/providers/admin_api.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/paged_listing.dart';

// The titles on the home screen, a page at a time: deleted ones too, highest rated first
class MediaProvider extends BaseProvider<Media>
    with AdminApi<Media>, PagedListing<Media> {
  MediaProvider() : super("Media");

  @override
  Media fromJson(data) => Media.fromJson(data);

  @override
  Future<PageOf<Media>> fetchPage(int page, String query) => getPage(
    "Media/GetList?include_deleted=true&order_by=rating"
    "&title=${Uri.encodeQueryComponent(query)}",
    Media.fromJson,
    page: page,
  );

  @override
  bool isSame(Media a, Media b) => a.media_id == b.media_id;
}
