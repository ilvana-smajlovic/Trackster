import 'package:trackster_mobile/activity_screen.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/home_screen.dart';
import 'package:trackster_mobile/favorites_screen.dart';
import 'package:trackster_mobile/followers_screen.dart';
import 'package:trackster_mobile/models/user.dart';
import 'package:trackster_mobile/models/user_follow.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/notification_provider.dart';
import 'package:trackster_mobile/providers/user_follow_provider.dart';
import 'package:trackster_mobile/profile_avatar_button.dart';
import 'package:trackster_mobile/profile_qr_dialog.dart';
import 'package:trackster_mobile/profile_screen.dart';
import 'package:trackster_mobile/theaters_map_screen.dart';
import 'package:trackster_mobile/stats_screen.dart';
import 'package:trackster_mobile/notifications_screen.dart';
import 'package:trackster_mobile/news_screen.dart';
import 'package:trackster_mobile/watchlists_screen.dart';

class Menu extends StatelessWidget {
  final user_id = 1;

  const Menu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      // On the Drawer (a Material) rather than a Container
      backgroundColor: const Color(0xFF2E2A4D),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF3C3A60)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => const ProfileQrDialog(),
                    );
                  },
                  child: const CurrentUserAvatar(radius: 30),
                ),
                SizedBox(height: 10),
                ValueListenableBuilder<User?>(
                  valueListenable: AuthProvider.userNotifier,
                  builder: (context, user, child) => Text(
                    user?.username ?? '',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                _FollowCounts(),
              ],
            ),
          ),
          _buildMenuItem(Icons.home, context.l10n.home, context, HomeScreen()),
          _buildMenuItem(
            Icons.favorite,
            context.l10n.favorites,
            context,
            FavoritesScreen(),
          ),
          _buildMenuItem(
            Icons.bookmark,
            context.l10n.watchlist,
            context,
            WatchlistScreen(),
          ),
          _buildMenuItem(
            Icons.history,
            context.l10n.activity,
            context,
            const ActivityScreen(),
          ),
          _buildMenuItem(
            Icons.bar_chart,
            context.l10n.stats,
            context,
            StatisticsScreen(),
          ),
          _buildMenuItem(
            Icons.theaters,
            context.l10n.theaters,
            context,
            TheatersScreen(),
          ),
          _buildMenuItem(
            Icons.newspaper,
            context.l10n.news,
            context,
            NewsScreen(),
          ),
          _buildMenuItem(
            Icons.notifications,
            context.l10n.notifications,
            context,
            NotificationsScreen(),
            trailing: _UnreadBadge(),
          ),
          Divider(color: Colors.white54),
          _buildMenuItem(
            Icons.settings,
            context.l10n.settings,
            context,
            ProfileScreen(),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    BuildContext context,
    Widget targetScreen, {
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(title, style: TextStyle(color: Colors.white)),
      trailing: trailing,
      onTap: () {
        // Navigate to MediaScreen with only the mediaId
        Navigator.push(
          context,
          MaterialPageRoute(builder: (BuildContext context) => targetScreen),
        );
      },
    );
  }
}

class _UnreadBadge extends StatefulWidget {
  @override
  _UnreadBadgeState createState() => _UnreadBadgeState();
}

class _UnreadBadgeState extends State<_UnreadBadge> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationProvider>().refreshUnreadCount().catchError(
      (error) => 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = context.watch<NotificationProvider>().unreadCount;
    if (count == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD0EC),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(
          color: Color(0xFF2E2A4D),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _FollowCounts extends StatefulWidget {
  @override
  _FollowCountsState createState() => _FollowCountsState();
}

class _FollowCountsState extends State<_FollowCounts> {
  late UserFollowProvider _provider;
  UserFollowLists? _lists;

  @override
  void initState() {
    super.initState();
    _provider = context.read<UserFollowProvider>();
    _provider.addListener(_fetchData);
    _fetchData();
  }

  @override
  void dispose() {
    _provider.removeListener(_fetchData);
    super.dispose();
  }

  Future<void> _fetchData() async {
    try {
      final lists = await _provider.getMyFollows();
      if (!mounted) return;
      setState(() {
        _lists = lists;
      });
    } catch (error) {
      debugPrint("Error fetching follow counts: $error");
    }
  }

  @override
  Widget build(BuildContext context) {
    // Until the counts load (or if they fail), the links still work without numbers
    final lists = _lists;

    return Row(
      children: [
        _buildLink(
          lists == null
              ? context.l10n.followers
              : context.l10n.followerCount(lists.followers.length),
          FollowersScreen.followersTab,
        ),
        Text(' · ', style: TextStyle(color: Colors.white54, fontSize: 12)),
        _buildLink(
          lists == null
              ? context.l10n.following
              : context.l10n.followingCount(lists.following.length),
          FollowersScreen.followingTab,
        ),
      ],
    );
  }

  Widget _buildLink(String text, int tab) {
    return Flexible(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (BuildContext context) =>
                  FollowersScreen(initialTab: tab),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ),
      ),
    );
  }
}
