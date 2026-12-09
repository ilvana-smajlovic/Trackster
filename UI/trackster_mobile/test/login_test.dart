import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/login_screen.dart';
import 'package:trackster_mobile/models/user.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';

class _FakeAuthProvider extends AuthProvider {
  final List<String> attempts = [];

  @override
  Future<User?> login(String username, String password) async {
    attempts.add(username);
    // Wrong username or password
    return null;
  }
}

void main() {
  late _FakeAuthProvider auth;

  setUp(() => auth = _FakeAuthProvider());

  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LoginScreen(authProvider: auth),
      ),
    );
  }

  Future<void> tapLogin(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
  }

  testWidgets('names each empty field under it without asking the server', (
    tester,
  ) async {
    await pumpLogin(tester);

    await tapLogin(tester);

    expect(find.text('Enter your username.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(auth.attempts, isEmpty);
  });

  testWidgets('keeps what was typed and only flags the missing field', (
    tester,
  ) async {
    await pumpLogin(tester);
    await tester.enterText(find.byType(TextField).first, 'jo');

    await tapLogin(tester);

    expect(find.text('Enter your username.'), findsNothing);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(find.text('jo'), findsOneWidget);
    expect(auth.attempts, isEmpty);
  });

  testWidgets('says a wrong username or password only after the server does', (
    tester,
  ) async {
    await pumpLogin(tester);
    await tester.enterText(find.byType(TextField).at(0), 'jo');
    await tester.enterText(find.byType(TextField).at(1), 'wrong-password');

    await tapLogin(tester);

    expect(auth.attempts, ['jo']);
    expect(find.text('Enter your username.'), findsNothing);
    expect(find.text('Enter your password.'), findsNothing);
  });
}
