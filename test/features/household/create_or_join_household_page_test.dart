import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nickmarket/features/household/presentation/pages/create_or_join_household_page.dart';

void main() {
  testWidgets('Começa no modo "Criar" mostrando o campo de nome da casa', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CreateOrJoinHouseholdPage()),
      ),
    );

    expect(find.widgetWithText(TextField, 'Nome da casa'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Código de convite'), findsNothing);
  });

  testWidgets('Alternar pra "Entrar com código" troca o campo exibido', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CreateOrJoinHouseholdPage()),
      ),
    );

    await tester.tap(find.text('Entrar com código'));
    await tester.pump();

    expect(find.widgetWithText(TextField, 'Código de convite'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Nome da casa'), findsNothing);
  });
}
