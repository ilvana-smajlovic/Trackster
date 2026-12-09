import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/notifications_screen.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/notification_provider.dart';

class PushNotifications {
  static final navigatorKey = GlobalKey<NavigatorState>();
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  static bool _available = false;
  static bool _registered = false;
  static bool _handledLaunchMessage = false;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
      _available = true;
    } catch (error) {
      debugPrint("Push notifications are off: $error");
      return;
    }

    // Android only shows a push itself when the app is in the background
    FirebaseMessaging.onMessage.listen(_showWhileOpen);
    FirebaseMessaging.onMessageOpenedApp.listen((_) => _openNotifications());
    // The API sends to FCM registration tokens (FirebaseAdmin), not to the new
    // installation ids from register()/onRegistered, so the token API stays
    // ignore: deprecated_member_use
    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      final context = navigatorKey.currentContext;
      if (_registered && context != null && AuthProvider.username != null) {
        context
            .read<NotificationProvider>()
            .registerDevice(token)
            .catchError(
              (error) => debugPrint("Error registering device: $error"),
            );
      }
    });
  }

  static Future<void> sync(NotificationProvider provider, bool enabled) async {
    if (!_available || AuthProvider.username == null) return;

    try {
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;

      if (enabled) {
        await provider.registerDevice(token);
      } else {
        await provider.unregisterDevice(token);
      }
      _registered = enabled;
    } catch (error) {
      debugPrint("Error syncing push notifications: $error");
    }
  }

  static Future<void> openLaunchNotification() async {
    if (!_available || _handledLaunchMessage) return;
    _handledLaunchMessage = true;

    final message = await FirebaseMessaging.instance.getInitialMessage();
    if (message != null) _openNotifications();
  }

  static void _openNotifications() {
    // Before login the screen couldn't load anything
    if (AuthProvider.username == null) return;
    navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (context) => NotificationsScreen()),
    );
  }

  static void _showWhileOpen(RemoteMessage message) {
    final context = navigatorKey.currentContext;
    final notification = message.notification;
    if (context == null || notification == null) return;

    context.read<NotificationProvider>().refreshUnreadCount().catchError(
      (error) => 0,
    );

    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          [
            notification.title,
            notification.body,
          ].where((text) => text != null && text.isNotEmpty).join('\n'),
        ),
        persist: false,
        action: SnackBarAction(
          label: context.l10n.open,
          onPressed: _openNotifications,
        ),
      ),
    );
  }
}
