import 'package:trackster_desktop/models/dashboard_stats.dart';
import 'package:trackster_desktop/providers/admin_api.dart';
import 'package:trackster_desktop/providers/base_provider.dart';

class DashboardProvider extends BaseProvider<DashboardStats>
    with AdminApi<DashboardStats> {
  DashboardProvider() : super("Dashboard");

  DashboardStats? stats;
  bool isLoading = false;
  String? loadError;

  @override
  DashboardStats fromJson(data) => DashboardStats.fromJson(data);

  Future<void> load() async {
    isLoading = true;
    loadError = null;
    notifyListeners();
    try {
      stats = fromJson(await send("GET", "Dashboard/GetStats"));
    } catch (e) {
      loadError = "Couldn't load the dashboard: $e";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
