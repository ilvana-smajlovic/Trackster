import 'package:trackster_mobile/models/media_person_role.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class MediaPersonRoleProvider extends BaseProvider<MediaPersonRole> {
  MediaPersonRoleProvider() : super("MediaPersonRole");

  @override
  MediaPersonRole fromJson(data) => MediaPersonRole.fromJson(data);

  Future<List<MediaPersonRole>> getPersonRole(int mediaId) => getAll(
    subRoute: "MediaPersonRole/GetList",
    queryParams: {'media_id': '$mediaId'},
  );
}
