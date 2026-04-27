import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:visualized_life/app.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const VisualizedLifeApp());
    await tester.pump();
    await tester.pump();
    // After DB init fails gracefully, the app falls through to MainShell
    // which shows the home screen with "首页" in the bottom nav.
    expect(find.text('首页'), findsOneWidget);
  });
}
