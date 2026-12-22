import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/core/branding/logo_mark.dart';

void main() {
  testWidgets('LogoMark paints at progress 0, 0.5, and 1.0 without throwing',
      (WidgetTester tester) async {
    for (final progress in [0.0, 0.5, 1.0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: LogoMark(size: 80, progress: progress),
            ),
          ),
        ),
      );

      expect(find.byType(LogoMark), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
