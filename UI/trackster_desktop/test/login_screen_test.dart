import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trackster_desktop/screens/login_screen.dart';

void main() {
  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
  }

  testWidgets('names each empty field under it without asking the server', (
    tester,
  ) async {
    await pumpLogin(tester);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your username'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    // Nothing was sent, so no answer from a server is shown
    expect(find.textContaining('Unable to connect'), findsNothing);
  });

  testWidgets('only flags the field that is missing', (tester) async {
    await pumpLogin(tester);
    await tester.enterText(find.byType(TextField).first, 'desktop');

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your username'), findsNothing);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(find.text('desktop'), findsOneWidget);
  });
}
