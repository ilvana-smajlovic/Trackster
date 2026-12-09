import 'package:trackster_desktop/models/admin_user.dart';
import 'package:trackster_desktop/providers/admin_api.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/paged_listing.dart';

class UsersProvider extends BaseProvider<AdminUser>
    with AdminApi<AdminUser>, PagedListing<AdminUser> {
  UsersProvider() : super("User");

  @override
  AdminUser fromJson(data) => AdminUser.fromJson(data);

  @override
  Future<PageOf<AdminUser>> fetchPage(int page, String query) => getPage(
    "User/GetList?search=${Uri.encodeQueryComponent(query)}",
    AdminUser.fromJson,
    page: page,
  );

  @override
  bool isSame(AdminUser a, AdminUser b) => a.id == b.id;

  Future<UserStats> getStats(int userId) async {
    final json = await send("GET", "UserStats/GetForUser/$userId");
    return UserStats.fromJson(json as Map<String, dynamic>);
  }

  Future<void> sendResetCode(int userId) =>
      send("POST", "User/SendResetCode/$userId");

  Future<AdminUser> setBanned(AdminUser user, bool banned) async {
    await send("PUT", "User/${banned ? 'Ban' : 'Unban'}/${user.id}");
    final updated = user.copyWith(banned: banned);
    items = [for (final u in items) u.id == user.id ? updated : u];
    notifyListeners();
    return updated;
  }
}
