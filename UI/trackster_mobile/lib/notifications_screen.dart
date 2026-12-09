import 'package:trackster_mobile/providers/api_errors.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/followers_screen.dart';
import 'package:trackster_mobile/media_list_widgets.dart';
import 'package:trackster_mobile/media_screen.dart';
import 'package:trackster_mobile/menu.dart';
import 'package:trackster_mobile/models/notification.dart';
import 'package:trackster_mobile/news_screen.dart';
import 'package:trackster_mobile/profile_avatar_button.dart';
import 'package:trackster_mobile/providers/notification_provider.dart';

// Everything the server has told the user about, newest first
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationsScreen> {
  static const _pageSize = 20;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  List<AppNotification> _notifications = [];
  int _total = 0;
  int _nextPage = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _failed = false;

  bool get _hasMore => _notifications.length < _total;

  late final NotificationProvider _provider;
  int _lastUnread = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.extentAfter < 300) _fetchNextPage();
    });
    // The count is polled every 30 seconds; a new notification reloads the list
    _provider = context.read<NotificationProvider>();
    _lastUnread = _provider.unreadCount;
    _provider.addListener(_onUnreadChanged);
    _fetchFirstPage();
  }

  void _onUnreadChanged() {
    final unread = _provider.unreadCount;
    if (unread > _lastUnread && !_isLoading) _fetchFirstPage();
    _lastUnread = unread;
  }

  @override
  void dispose() {
    _provider.removeListener(_onUnreadChanged);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchFirstPage() async {
    final provider = context.read<NotificationProvider>();
    try {
      // The page and the unread count are independent, so both load at once
      final pageRequest = provider.getMine(page: 0, pageSize: _pageSize);
      await Future.wait<Object?>([pageRequest, provider.refreshUnreadCount()]);
      final result = await pageRequest;
      if (!mounted) return;
      setState(() {
        _notifications = result.result;
        _total = result.count;
        _nextPage = 1;
        _isLoading = false;
        _failed = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _failed = _notifications.isEmpty;
      });
    }
  }

  Future<void> _fetchNextPage() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;
    setState(() {
      _isLoadingMore = true;
    });

    try {
      final result = await context.read<NotificationProvider>().getMine(
        page: _nextPage,
        pageSize: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        // New notifications shift the pages along, so skip ones already shown
        final shown = _notifications.map((n) => n.notification_id).toSet();
        _notifications.addAll(
          result.result.where((n) => !shown.contains(n.notification_id)),
        );
        _total = result.count;
        _nextPage++;
        _isLoadingMore = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _markAllRead() async {
    try {
      await context.read<NotificationProvider>().markAllRead();
      if (!mounted) return;
      setState(() {
        for (final notification in _notifications) {
          notification.is_read = true;
        }
      });
    } catch (error) {
      debugPrint("Error marking notifications read: $error");
    }
  }

  // From the tile's menu, without opening what it's about
  Future<void> _setRead(AppNotification notification, bool read) async {
    if (notification.is_read == read) return;
    final provider = context.read<NotificationProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final failedText = context.l10n.cannotConnect;

    setState(() => notification.is_read = read);
    try {
      if (read) {
        await provider.markRead(notification.notification_id);
      } else {
        await provider.markUnread(notification.notification_id);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => notification.is_read = !read);
      messenger.showSnackBar(
        SnackBar(content: Text(errorText(context, error, failedText))),
      );
    }
  }

  void _open(AppNotification notification) {
    if (!notification.is_read) {
      setState(() {
        notification.is_read = true;
      });
      context
          .read<NotificationProvider>()
          .markRead(notification.notification_id)
          .catchError((error) => debugPrint("Error marking read: $error"));
    }

    final target = _targetScreen(notification);
    if (target != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => target));
    }
  }

  Widget? _targetScreen(AppNotification notification) {
    switch (notification.notification_type) {
      case NotificationTypes.news:
        return NewsScreen();
      case NotificationTypes.newFollower:
        return FollowersScreen(initialTab: FollowersScreen.followersTab);
      case NotificationTypes.reviewLiked:
      case NotificationTypes.reviewApproved:
      case NotificationTypes.reviewRejected:
      case NotificationTypes.watchlistRelease:
        return notification.media_id == null
            ? null
            : MediaScreen(mediaId: notification.media_id!);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = _notifications.any((n) => !n.is_read);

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
          Row(
            children: [
              Expanded(child: PageTitle(context.l10n.notifications)),
              if (hasUnread)
                Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 8),
                  child: TextButton(
                    onPressed: _markAllRead,
                    child: Text(
                      context.l10n.markAllRead,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          Divider(height: 1, thickness: 1.5, color: kListDividerColor),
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

    if (_failed || _notifications.isEmpty) {
      // Still scrollable so pulling down can try again
      return RefreshIndicator(
        onRefresh: _fetchFirstPage,
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 80),
              child: Text(
                _failed
                    ? context.l10n.notificationsLoadFailed
                    : context.l10n.noNotifications,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: Colors.white70),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchFirstPage,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _notifications.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _notifications.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            );
          }
          final notification = _notifications[index];
          return _NotificationTile(
            notification: notification,
            onTap: () => _open(notification),
            onSetRead: (read) => _setRead(notification, read),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;
  final ValueChanged<bool> onSetRead;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onSetRead,
  });

  static IconData _icon(String type) {
    switch (type) {
      case NotificationTypes.news:
        return Icons.newspaper;
      case NotificationTypes.newFollower:
        return Icons.person_add;
      case NotificationTypes.reviewLiked:
        return Icons.thumb_up;
      case NotificationTypes.reviewApproved:
        return Icons.rate_review;
      case NotificationTypes.reviewRejected:
        return Icons.report_gmailerrorred;
      case NotificationTypes.watchlistRelease:
        return Icons.movie;
      case NotificationTypes.passwordChanged:
        return Icons.lock;
      default:
        return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = !notification.is_read;
    final time = notification.scheduled_time;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          // Unread ones stand out until they're opened
          color: unread ? Colors.white.withValues(alpha: 0.12) : null,
          border: Border(bottom: BorderSide(color: kListDividerColor)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: kChipSelectedColor,
              child: Icon(
                _icon(notification.notification_type),
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      // Read or unread, in words as well as the dot
                      Container(
                        key: ValueKey(
                          'notification-status-${notification.notification_id}',
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: unread
                              ? const Color(0xFFFFD0EC)
                              : Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          unread
                              ? context.l10n.statusUnread
                              : context.l10n.statusRead,
                          style: TextStyle(
                            color: unread
                                ? const Color(0xFF4E3F6E)
                                : Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (time != null) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            DateFormat('d. M. y. HH:mm').format(time.toLocal()),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (unread)
              Container(
                margin: const EdgeInsets.only(left: 8, top: 6),
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFD0EC),
                  shape: BoxShape.circle,
                ),
              ),
            PopupMenuButton<bool>(
              key: ValueKey(
                'notification-menu-${notification.notification_id}',
              ),
              tooltip: context.l10n.notificationActions,
              icon: const Icon(Icons.more_vert, color: Colors.white70),
              padding: EdgeInsets.zero,
              onSelected: onSetRead,
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: unread,
                  child: Row(
                    children: [
                      Icon(
                        unread
                            ? Icons.mark_email_read_outlined
                            : Icons.mark_email_unread_outlined,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        unread
                            ? context.l10n.markAsRead
                            : context.l10n.markAsUnread,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
