// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:smart_coffee_mobile/main.dart' as app_entry;

void main() {
  testWidgets('main bootstraps the app without exposing demo UI', (
    tester,
  ) async {
    await app_entry.main();
    await tester.pumpAndSettle();

    expect(find.text('SMART Coffee & Bakery'), findsOneWidget);
    expect(find.text('App configuration needs attention.'), findsOneWidget);
    expect(find.textContaining('Hello my name is thea kakda'), findsNothing);
    expect(find.textContaining('You have pushed the button'), findsNothing);
    expect(find.byTooltip('Increment'), findsNothing);
  });
}
