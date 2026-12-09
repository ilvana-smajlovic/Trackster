import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/models/user.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/user_provider.dart';
import 'package:trackster_mobile/sign_up_screen.dart';

class _FakeAuthProvider extends AuthProvider {
  Object? registerError;
  Object? googleError;
  final List<Map<String, String>> registered = [];
  int googleAttempts = 0;

  @override
  Future<User> register({
    required String username,
    required String email,
    required String password,
    required String passwordRepeat,
  }) async {
    registered.add({
      'username': username,
      'email': email,
      'password': password,
      'password_repeat': passwordRepeat,
    });
    throw registerError ?? UserInputException('Something else');
  }

  @override
  Future<User?> googleLogin() async {
    googleAttempts++;
    if (googleError != null) throw googleError!;
    // The user closed Google's account picker
    return null;
  }
}

void main() {
  late _FakeAuthProvider auth;

  setUp(() => auth = _FakeAuthProvider());

  Widget app(Widget home, {Locale? locale}) => MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  Future<void> fill(
    WidgetTester tester, {
    String username = 'jane.doe',
    String email = 'jane@example.com',
    String password = 'longenough',
    String? repeat,
  }) async {
    await tester.enterText(find.byKey(const Key('sign-up-username')), username);
    await tester.enterText(find.byKey(const Key('sign-up-email')), email);
    await tester.enterText(find.byKey(const Key('sign-up-password')), password);
    await tester.enterText(
      find.byKey(const Key('sign-up-repeat')),
      repeat ?? password,
    );
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('sign-up-button')));
    await tester.tap(find.byKey(const Key('sign-up-button')));
    await tester.pumpAndSettle();
  }

  testWidgets('checks every field before sending', (tester) async {
    await tester.pumpWidget(app(SignUpScreen(authProvider: auth)));

    await fill(
      tester,
      username: 'x',
      email: 'not-an-email',
      password: 'short',
      repeat: 'shorts',
    );
    await submit(tester);

    expect(auth.registered, isEmpty);
    expect(
      find.text(
        'Username must be 3-30 letters, numbers, dots, dashes or underscores.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Enter an email address in the format name@example.com.'),
      findsOneWidget,
    );
    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );
    expect(find.text("Passwords don't match."), findsOneWidget);
  });

  testWidgets('sends trimmed values', (tester) async {
    await tester.pumpWidget(app(SignUpScreen(authProvider: auth)));

    await fill(tester, username: ' jane.doe ', email: ' jane@example.com ');
    await submit(tester);

    expect(auth.registered.single, {
      'username': 'jane.doe',
      'email': 'jane@example.com',
      'password': 'longenough',
      'password_repeat': 'longenough',
    });
  });

  testWidgets('shows a taken username by its field, in the app language', (
    tester,
  ) async {
    auth.registerError = UserInputException('Username is already taken');
    await tester.pumpWidget(
      app(SignUpScreen(authProvider: auth), locale: const Locale('bs')),
    );

    await fill(tester);
    await submit(tester);

    final l10n = AppLocalizations.of(tester.element(find.byType(SignUpScreen)));
    expect(find.text(l10n.errorUsernameTaken), findsOneWidget);
  });

  testWidgets('shows a taken email by its field', (tester) async {
    auth.registerError = UserInputException('Email is already in use');
    await tester.pumpWidget(app(SignUpScreen(authProvider: auth)));

    await fill(tester);
    await submit(tester);

    expect(find.text('This email is already in use.'), findsOneWidget);
  });

  testWidgets('says when the server can\'t be reached', (tester) async {
    auth.registerError = Exception('offline');
    await tester.pumpWidget(app(SignUpScreen(authProvider: auth)));

    await fill(tester);
    await submit(tester);

    expect(
      find.text('Unable to connect to the server. Please try again.'),
      findsOneWidget,
    );
  });
}
