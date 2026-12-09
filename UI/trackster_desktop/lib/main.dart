import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/providers/add_media_provider.dart';
import 'package:trackster_desktop/providers/auth_provider.dart';
import 'package:trackster_desktop/providers/add_person_provider.dart';
import 'package:trackster_desktop/providers/dashboard_provider.dart';
import 'package:trackster_desktop/providers/reference_data_provider.dart';
import 'package:trackster_desktop/providers/reports_provider.dart';
import 'package:trackster_desktop/providers/reviews_provider.dart';
import 'package:trackster_desktop/providers/users_provider.dart';
import 'package:trackster_desktop/providers/media_provider.dart';
import 'package:trackster_desktop/screens/home_screen.dart';
import 'package:trackster_desktop/screens/login_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MediaProvider()),
        ChangeNotifierProvider(create: (_) => AddMediaProvider()),
        ChangeNotifierProvider(create: (_) => AddPersonProvider()),
        ChangeNotifierProvider(create: (_) => UsersProvider()),
        ChangeNotifierProvider(create: (_) => ReviewsProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => ReportsProvider()),
        ChangeNotifierProvider(create: (_) => ReferenceDataProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // So an expired session can send the admin back to the login screen
      navigatorKey: AuthProvider.navigatorKey,
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}
