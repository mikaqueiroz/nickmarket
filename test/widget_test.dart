import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nickmarket/app.dart';

void main() {
  testWidgets('NickMarketApp renders the brand mark', (WidgetTester tester) async {
    await tester.pumpWidget(const NickMarketApp());

    expect(find.textContaining('Nick'), findsWidgets);
    expect(find.textContaining('Market'), findsWidgets);
  });

  testWidgets('NickMarketApp uses Material 3', (WidgetTester tester) async {
    await tester.pumpWidget(const NickMarketApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
  });
}
