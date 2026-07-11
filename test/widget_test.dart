// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:scheduli/main.dart';

void main() {
  testWidgets('Scheduli MVP renders recommendations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ScheduliApp());

    expect(find.text('스캐줄리'), findsWidgets);
    expect(find.text('모두 가능한 시간'), findsWidgets);
    expect(find.text('한 명만 조율하면 가능'), findsWidgets);
    expect(find.text('Flutter app'), findsOneWidget);
  });

  testWidgets('Availability chips update the recommendation board', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ScheduliApp());

    expect(find.textContaining('민지님만 조율하면 가능'), findsWidgets);

    final tuesdaySlot = find.text('화 17:00').first;
    await tester.ensureVisible(tuesdaySlot);
    await tester.tap(tuesdaySlot);
    await tester.pump();

    expect(find.textContaining('화 17:00'), findsWidgets);
  });
}
