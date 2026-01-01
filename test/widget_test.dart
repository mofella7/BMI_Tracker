// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.


import 'package:flutter_test/flutter_test.dart';

import 'package:indexly/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that we are on the Auth Screen
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Create Account'), findsNothing);

    // Toggle to Sign Up
    await tester.tap(find.text("Don't have an account? Sign Up"));
    await tester.pump();

    // Verify Sign Up mode
    expect(find.text('Create Account'), findsOneWidget);
  });
}
