import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/menu.dart';
import 'package:trackster_mobile/media_list_widgets.dart';
import 'package:trackster_mobile/models/user_follow.dart';
import 'package:trackster_mobile/profile_avatar_button.dart';
import 'package:trackster_mobile/providers/user_follow_provider.dart';

const _kAvatarColors = [
  Color(0xFFBD0026),
  Color(0xFFFD8D3C),
  Color(0xFF7A0076),
  Color(0xFF2A3580),
];

class FollowersScreen extends StatefulWidget {
  static const followersTab = 0;
  static const followingTab = 1;

  final int initialTab;

  const FollowersScreen({super.key, this.initialTab = followersTab});

  @override
  _FollowersScreenState createState() => _FollowersScreenState();
}

class _FollowersScreenState extends State<FollowersScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;
  late UserFollowProvider _provider;
  UserFollowLists? _lists;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    _tabController.addListener(_handleTabChange);
    // Following someone from the drawer's QR scanner can happen on top of this screen
    _provider = context.read<UserFollowProvider>();
    _provider.addListener(_fetchData);
    _fetchData();
  }

  @override
  void dispose() {
    _provider.removeListener(_fetchData);
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  void _handleTabChange() {
    setState(() {});
  }

  Future<void> _fetchData() async {
    try {
      final lists = await _provider.getMyFollows();
      if (!mounted) return;
      setState(() {
        _lists = lists;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint("Error fetching follows: $error");
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final showingFollowers =
        _tabController.index == FollowersScreen.followersTab;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF81689D),
      drawer: Menu(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            _scaffoldKey.currentState!.openDrawer();
          },
        ),
        actions: const [ProfileAvatarButton()],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageTitle(
            showingFollowers ? context.l10n.followers : context.l10n.following,
          ),
          // Tab Bar with a divider between the two tabs
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: kListDividerColor),
                bottom: BorderSide(color: kListDividerColor),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.white,
                  indicatorWeight: 2,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white60,
                  labelStyle: const TextStyle(fontSize: 16),
                  tabs: [
                    Tab(text: context.l10n.followers),
                    Tab(text: context.l10n.following),
                  ],
                ),
                IgnorePointer(
                  child: Container(
                    width: 1,
                    height: 32,
                    color: kListDividerColor,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final lists = _lists;
    if (lists == null) {
      return _FollowMessage(context.l10n.followListError);
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _FollowList(
          users: lists.followers,
          emptyText: context.l10n.noFollowers,
        ),
        _FollowList(
          users: lists.following,
          emptyText: context.l10n.notFollowingAnyone,
          onUnfollow: _unfollow,
        ),
      ],
    );
  }

  // Asked first; the list reloads through the provider's listener
  Future<void> _unfollow(FollowUser user) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.unfollowTitle(user.username)),
        content: Text(l10n.unfollowMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('confirm-unfollow'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.unfollow),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await _provider.unfollowUser(user.user_id!);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.unfollowed(user.username))),
      );
    } catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(errorText(context, error, l10n.unfollowFailed))),
      );
    }
  }
}

class _FollowMessage extends StatelessWidget {
  final String text;

  const _FollowMessage(this.text);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, color: Colors.white70),
        ),
      ),
    );
  }
}

class _FollowList extends StatelessWidget {
  final List<FollowUser> users;
  final String emptyText;
  final ValueChanged<FollowUser>? onUnfollow;

  const _FollowList({
    required this.users,
    required this.emptyText,
    this.onUnfollow,
  });

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return _FollowMessage(emptyText);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: users.length,
      itemBuilder: (context, index) =>
          _FollowTile(users[index], onUnfollow: onUnfollow),
    );
  }
}

class _FollowTile extends StatelessWidget {
  final FollowUser user;
  final ValueChanged<FollowUser>? onUnfollow;

  const _FollowTile(this.user, {this.onUnfollow});

  @override
  Widget build(BuildContext context) {
    final count = user.follower_count;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _UserAvatar(user),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  user.username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
              if (onUnfollow != null)
                OutlinedButton(
                  key: Key('unfollow-${user.user_id}'),
                  onPressed: () => onUnfollow!(user),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(context.l10n.unfollow),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.followerCount(count),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  static const _size = 44.0;

  final FollowUser user;

  const _UserAvatar(this.user);

  @override
  Widget build(BuildContext context) {
    final picture = profilePictureUrl(user.profile_picture);
    final initial = _buildInitial();

    return ClipOval(
      child: picture != null
          ? Image.network(
              picture,
              headers: imageHeaders(picture),
              width: _size,
              height: _size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => initial,
            )
          : initial,
    );
  }

  // Colored by username so a user keeps the same color everywhere
  Widget _buildInitial() {
    final name = user.username;
    final colorIndex =
        name.codeUnits.fold<int>(0, (sum, unit) => sum + unit) %
        _kAvatarColors.length;

    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      color: _kAvatarColors[colorIndex],
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: const TextStyle(color: Colors.white, fontSize: 22),
      ),
    );
  }
}
