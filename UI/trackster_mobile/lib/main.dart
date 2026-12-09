import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/providers/settings_provider.dart';
import 'package:trackster_mobile/providers/favorites_provider.dart';
import 'package:trackster_mobile/providers/genre_media_provider.dart';
import 'package:trackster_mobile/providers/media_person_role.dart';
import 'package:trackster_mobile/providers/media_provider.dart';
import 'package:trackster_mobile/providers/movie_provider.dart';
import 'package:trackster_mobile/providers/person_provider.dart';
import 'package:trackster_mobile/providers/tvshow_provider.dart';
import 'package:trackster_mobile/providers/user_follow_provider.dart';
import 'package:trackster_mobile/providers/user_provider.dart';
import 'package:trackster_mobile/providers/user_stats_provider.dart';
import 'package:trackster_mobile/providers/watchlist_movie_provider.dart';
import 'package:trackster_mobile/providers/watchlist_show_provider.dart';
import 'package:trackster_mobile/providers/review_provider.dart';
import 'package:trackster_mobile/providers/theater_provider.dart';
import 'package:trackster_mobile/providers/news_provider.dart';
import 'package:trackster_mobile/providers/notification_provider.dart';
import 'package:trackster_mobile/push_notifications.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';

import 'home_screen.dart';
import 'login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Loaded first so the app doesn't open in the wrong language
  final settings = SettingsProvider();
  await settings.load();
  await PushNotifications.init();

  // Still signed in from last time? Then straight to the home screen
  final signedIn = await AuthProvider.restoreSession();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => MovieProvider()),
        ChangeNotifierProvider(create: (_) => TvShowProvider()),
        ChangeNotifierProvider(create: (_) => GenreMediaProvider()),
        ChangeNotifierProvider(create: (_) => MediaPersonRoleProvider()),
        ChangeNotifierProvider(create: (_) => MediaProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => WatchlistMovieProvider()),
        ChangeNotifierProvider(create: (_) => WatchlistTvShowProvider()),
        ChangeNotifierProvider(create: (_) => PersonProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => UserStatsProvider()),
        ChangeNotifierProvider(create: (_) => UserFollowProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => TheaterProvider()),
        ChangeNotifierProvider(create: (_) => NewsProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MyApp(initialRoute: signedIn ? '/home' : '/login'),
    ),
  );

  // Signed in from last time: sync the language and push token, as a login would
  if (signedIn) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = PushNotifications.navigatorKey.currentContext;
      if (context != null) completeLogin(context, navigate: false);
    });
  }
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, this.initialRoute = '/login'});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Let push notifications show a message and open screens from outside a widget
      navigatorKey: PushNotifications.navigatorKey,
      scaffoldMessengerKey: PushNotifications.messengerKey,
      locale: context.watch<SettingsProvider>().locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      initialRoute: initialRoute,
      routes: {
        '/login': (context) => LoginScreen(),
        '/home': (context) => HomeScreen(), // Ensure HomeScreen is defined
      },
    );
  }
}
