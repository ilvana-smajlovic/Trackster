import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/user_provider.dart'
    show UserInputException;
import 'package:trackster_mobile/reset_password_screen.dart';

// Accepts code 123456 only, and answers like the API otherwise
class _FakeAuthProvider extends AuthProvider {
  final List<Map<String, String>> resets = [];
  final List<String> resent = [];
  String? refuseWith;

  @override
  Future<void> resetPassword({
    required String usernameOrEmail,
    required String code,
    required String password,
    required String passwordRepeat,
  }) async {
    if (refuseWith != null) throw UserInputException(refuseWith);
    if (code != '123456') {
      throw UserInputException('The code is wrong or has expired');
    }
    resets.add({
      'account': usernameOrEmail,
      'code': code,
      'password': password,
    });
  }

  @override
  Future<void> forgotPassword(String usernameOrEmail) async {
    resent.add(usernameOrEmail);
  }
}

void main() {
  late _FakeAuthProvider auth;

  setUp(() => auth = _FakeAuthProvider());

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ResetPasswordScreen(account: 'jo', authProvider: auth),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> fill(
    WidgetTester tester, {
    String code = '123456',
    String password = 'NewPass#1',
    String? repeat,
  }) async {
    await tester.enterText(find.byKey(const Key('reset-code')), code);
    await tester.enterText(find.byKey(const Key('reset-password')), password);
    await tester.enterText(
      find.byKey(const Key('reset-repeat')),
      repeat ?? password,
    );
    await tester.tap(find.byKey(const Key('reset-button')));
    await tester.pumpAndSettle();
  }

  testWidgets('checks the fields before sending', (tester) async {
    await open(tester);

    await fill(tester, code: '123', password: 'short', repeat: 'other');

    expect(find.text('Enter the 6-digit code from the email.'), findsOneWidget);
    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );
    expect(find.text("Passwords don't match."), findsOneWidget);
    expect(auth.resets, isEmpty);
  });

  testWidgets('the code field takes only 6 digits', (tester) async {
    await open(tester);

    await tester.enterText(find.byKey(const Key('reset-code')), '12a34-5678');
    await tester.pump();

    expect(find.text('123456'), findsOneWidget);
  });

  testWidgets('shows a wrong code by the code field', (tester) async {
    await open(tester);

    await fill(tester, code: '654321');

    expect(find.text('The code is wrong or has expired.'), findsOneWidget);
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
  });

  testWidgets('says when there were too many wrong codes', (tester) async {
    await open(tester);
    auth.refuseWith = 'Too many wrong codes. Ask for a new one.';

    await fill(tester);

    expect(find.text('Too many wrong codes. Send a new one.'), findsOneWidget);
  });

  testWidgets('a right code changes the password and goes back to login', (
    tester,
  ) async {
    await open(tester);

    await fill(tester);

    expect(auth.resets, [
      {'account': 'jo', 'code': '123456', 'password': 'NewPass#1'},
    ]);
    expect(find.byType(ResetPasswordScreen), findsNothing);
    expect(
      find.text('Password changed. Log in with your new password.'),
      findsOneWidget,
    );
  });

  testWidgets('can send a new code', (tester) async {
    await open(tester);

    await tester.tap(find.byKey(const Key('reset-resend')));
    await tester.pumpAndSettle();

    expect(auth.resent, ['jo']);
    expect(
      find.text('If that account exists, a code is on its way to its email.'),
      findsOneWidget,
    );
  });
}
