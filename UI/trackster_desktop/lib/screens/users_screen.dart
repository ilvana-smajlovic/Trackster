import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/app_colors.dart';
import 'package:trackster_desktop/models/admin_user.dart';
import 'package:trackster_desktop/providers/base_provider.dart';
import 'package:trackster_desktop/providers/users_provider.dart';
import 'package:trackster_desktop/screens/user_details_screen.dart';
import 'package:trackster_desktop/widgets/admin_shell.dart';
import 'package:trackster_desktop/widgets/form_widgets.dart';

String formatJoined(DateTime d) =>
    "${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}";

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final provider = context.read<UsersProvider>();
      provider.query = "";
      provider.reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UsersProvider>();
    final users = provider.items;

    return AdminShell(
      section: AdminSection.users,
      searchHint: "Search users",
      onSearch: provider.search,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormTitle(
              provider.isLoading && provider.items.isEmpty
                  ? "Users"
                  : "Users (${provider.total})",
            ),
            const SizedBox(height: 16),
            Expanded(child: _body(provider, users)),
          ],
        ),
      ),
    );
  }

  Widget _body(UsersProvider provider, List<AdminUser> users) {
    if (provider.isLoading && provider.items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (provider.loadError != null) {
      return Align(
        alignment: Alignment.topLeft,
        child: ErrorBanner(
          message: provider.loadError!,
          onRetry: provider.reload,
        ),
      );
    }
    if (users.isEmpty) {
      return const Text(
        "No users found",
        style: TextStyle(color: Colors.white70),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        children: [
          const _HeaderRow(),
          Expanded(
            child: LoadMoreOnScroll(
              onLoadMore: provider.loadMore,
              child: ListView.separated(
                itemCount: users.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: AppColors.cardDivider),
                itemBuilder: (_, i) => _UserRow(
                  user: users[i],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UserDetailsScreen(user: users[i]),
                    ),
                  ),
                ),
              ),
            ),
          ),
          LoadingMoreBar(visible: provider.isLoading),
        ],
      ),
    );
  }
}

const _cellText = TextStyle(color: AppColors.label, fontSize: 13);

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: AppColors.label,
      fontSize: 13,
      fontWeight: FontWeight.bold,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.label, width: 1.2)),
      ),
      child: const Row(
        children: [
          SizedBox(width: 48),
          Expanded(flex: 3, child: Text("Username", style: style)),
          Expanded(flex: 4, child: Text("Email", style: style)),
          Expanded(flex: 2, child: Text("Joined", style: style)),
          Expanded(flex: 2, child: Text("Status", style: style)),
          SizedBox(width: 24),
        ],
      ),
    );
  }
}

class _UserRow extends StatelessWidget {
  final AdminUser user;
  final VoidCallback onTap;

  const _UserRow({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            ImageAvatar(url: imageUrl(user.picture), fallback: user.username),
            const SizedBox(width: 16),
            Expanded(
              flex: 3,
              child: Text(
                user.username,
                overflow: TextOverflow.ellipsis,
                style: _cellText.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                user.email ?? "",
                overflow: TextOverflow.ellipsis,
                style: _cellText,
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                user.createdAt == null ? "" : formatJoined(user.createdAt!),
                style: _cellText,
              ),
            ),
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: StatusChip(banned: user.banned),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.label),
          ],
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final bool banned;

  const StatusChip({super.key, required this.banned});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: banned ? const Color(0xFF7A0019) : AppColors.label,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        banned ? "Banned" : "Active",
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
