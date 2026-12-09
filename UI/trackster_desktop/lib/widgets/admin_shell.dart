import 'package:material_ui/material_ui.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/providers/auth_provider.dart';
import 'package:trackster_desktop/screens/dashboard_screen.dart';
import 'package:trackster_desktop/screens/people_screen.dart';
import 'package:trackster_desktop/screens/reference_data_screen.dart';
import 'package:trackster_desktop/screens/reports_screen.dart';
import 'package:trackster_desktop/screens/reviews_screen.dart';
import 'package:trackster_desktop/screens/users_screen.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';

enum AdminSection {
  home,
  people,
  reviews,
  dashboard,
  reports,
  users,
  referenceData,
}

class AdminShell extends StatelessWidget {
  final AdminSection section;
  final Widget child;

  final ValueChanged<String>? onSearch;
  final String searchHint;

  final bool showBack;

  const AdminShell({
    super.key,
    required this.section,
    required this.child,
    this.onSearch,
    this.searchHint = "Search",
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Sidebar(section: section),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  onSearch: onSearch,
                  hint: searchHint,
                  showBack: showBack,
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final AdminSection section;

  const _Sidebar({required this.section});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      color: AppColors.sidebar,
      child: Column(
        children: [
          const SizedBox(height: 120),
          _item(context, AdminSection.home, Icons.home, "Home"),
          _item(context, AdminSection.people, Icons.groups, "People"),
          _item(
            context,
            AdminSection.reviews,
            Icons.rate_review_outlined,
            "Reviews",
          ),
          _item(context, AdminSection.dashboard, Icons.bar_chart, "Dashboard"),
          _item(
            context,
            AdminSection.reports,
            Icons.picture_as_pdf_outlined,
            "Reports",
          ),
          _item(context, AdminSection.users, Icons.manage_accounts, "Users"),
          _item(
            context,
            AdminSection.referenceData,
            Icons.category_outlined,
            "Reference data",
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    AdminSection item,
    IconData icon,
    String title,
  ) {
    final selected = item == section;
    return Material(
      color: selected ? AppColors.sidebarSelected : Colors.transparent,
      child: InkWell(
        onTap: () {
          // Each section starts from Home, so Back always leads there
          final navigator = Navigator.of(context);
          switch (item) {
            case AdminSection.home:
              navigator.popUntil((route) => route.isFirst);
            case AdminSection.people:
              navigator.popUntil((route) => route.isFirst);
              navigator.push(
                MaterialPageRoute(builder: (_) => const PeopleScreen()),
              );
            case AdminSection.users:
              navigator.popUntil((route) => route.isFirst);
              navigator.push(
                MaterialPageRoute(builder: (_) => const UsersScreen()),
              );
            case AdminSection.reviews:
              navigator.popUntil((route) => route.isFirst);
              navigator.push(
                MaterialPageRoute(builder: (_) => const ReviewsScreen()),
              );
            case AdminSection.dashboard:
              navigator.popUntil((route) => route.isFirst);
              navigator.push(
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              );
            case AdminSection.reports:
              navigator.popUntil((route) => route.isFirst);
              navigator.push(
                MaterialPageRoute(builder: (_) => const ReportsScreen()),
              );
            case AdminSection.referenceData:
              navigator.popUntil((route) => route.isFirst);
              navigator.push(
                MaterialPageRoute(builder: (_) => const ReferenceDataScreen()),
              );
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 20),
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final ValueChanged<String>? onSearch;
  final String hint;
  final bool showBack;

  const _TopBar({this.onSearch, required this.hint, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    final canGoBack = showBack && Navigator.of(context).canPop();

    return Container(
      height: 64,
      color: AppColors.topBar,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (canGoBack)
            IconButton(
              tooltip: "Back",
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          const Spacer(),
          if (onSearch != null) ...[
            Container(
              width: 360,
              height: 40,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.muted.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: TextField(
                onChanged: onSearch,
                textAlignVertical: TextAlignVertical.center,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.searchField,
                  isCollapsed: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.white60,
                    size: 18,
                  ),
                  hintText: hint,
                  hintStyle: const TextStyle(
                    color: Colors.white60,
                    fontSize: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(3),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const Spacer(),
          ],
          PopupMenuButton<String>(
            tooltip: "Account",
            offset: const Offset(0, 56),
            onSelected: (value) {
              if (value == "logout") _logout(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: "logout",
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18),
                    SizedBox(width: 12),
                    Text("Log out"),
                  ],
                ),
              ),
            ],
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.account_circle, color: Colors.white, size: 28),
                Text(
                  AuthProvider.username ?? "Admin",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const DialogHeader("Log out?", color: null),
        content: const Text("You'll need to log in again to keep working."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Log out"),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await AuthProvider.logout();
    // Drop every admin screen, so Back can't lead into the app again
    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
  }
}
