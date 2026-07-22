import 'package:flutter_test/flutter_test.dart';
import 'package:nickmarket/features/purchase_history/domain/entities/purchase_record.dart';
import 'package:nickmarket/features/reports/domain/reports_analytics.dart';
import 'package:nickmarket/features/shopping_session/domain/entities/shopping_session.dart';

PurchaseRecord _record({
  required String productId,
  required double finalPrice,
  required double saved,
  required DateTime at,
}) {
  return PurchaseRecord(
    id: 'r-$productId-${at.toIso8601String()}',
    productId: productId,
    productName: productId,
    marketId: 'extra',
    marketName: 'Extra',
    originalPrice: finalPrice + saved,
    quantity: 1,
    unit: 'un',
    finalPrice: finalPrice,
    effectivePricePerUnit: finalPrice,
    savingsAmount: saved,
    purchasedBy: 'nick-uid',
    purchasedAt: at,
  );
}

void main() {
  group('ReportsAnalytics', () {
    test('histórico vazio retorna ReportsAnalytics.empty', () {
      final result = ReportsAnalytics.compute(records: const [], sessions: const []);
      expect(result.totalSpentThisMonth, 0);
      expect(result.monthlySpend, isEmpty);
    });

    test('gasto e economia do mês atual somam só os registros daquele mês', () {
      final now = DateTime(2026, 7, 15);
      final records = [
        _record(productId: 'arroz', finalPrice: 20, saved: 2, at: DateTime(2026, 7, 5)),
        _record(productId: 'leite', finalPrice: 5, saved: 0.5, at: DateTime(2026, 7, 10)),
        _record(productId: 'cafe', finalPrice: 12, saved: 1, at: DateTime(2026, 6, 20)),
      ];

      final result = ReportsAnalytics.compute(records: records, sessions: const [], now: now);

      expect(result.totalSpentThisMonth, closeTo(25, 0.01));
      expect(result.totalSavedThisMonth, closeTo(2.5, 0.01));
    });

    test('monthlySpend cobre os últimos meses em ordem crescente, mesmo sem dados', () {
      final now = DateTime(2026, 7, 15);
      final records = [_record(productId: 'arroz', finalPrice: 20, saved: 0, at: DateTime(2026, 5, 1))];

      final result = ReportsAnalytics.compute(records: records, sessions: const [], now: now, monthsBack: 3);

      expect(result.monthlySpend.map((m) => '${m.year}-${m.month}'), ['2026-5', '2026-6', '2026-7']);
      expect(result.monthlySpend.first.spent, 20);
      expect(result.monthlySpend.last.spent, 0);
    });

    test('ticket médio ignora sessões sem itens', () {
      final sessions = [
        ShoppingSession(
          id: 's1',
          marketId: 'extra',
          marketName: 'Extra',
          status: SessionStatus.completed,
          totalSpent: 100,
          totalSaved: 10,
          itemCount: 5,
        ),
        ShoppingSession(
          id: 's2',
          marketId: 'extra',
          marketName: 'Extra',
          status: SessionStatus.completed,
          totalSpent: 0,
          totalSaved: 0,
          itemCount: 0,
        ),
      ];
      final records = [_record(productId: 'arroz', finalPrice: 20, saved: 0, at: DateTime(2026, 7, 1))];

      final result = ReportsAnalytics.compute(records: records, sessions: sessions, now: DateTime(2026, 7, 15));

      expect(result.avgTicket, 100);
    });

    test('produtos mais comprados ordenado por frequência, top 5', () {
      final records = [
        _record(productId: 'arroz', finalPrice: 20, saved: 0, at: DateTime(2026, 7, 1)),
        _record(productId: 'arroz', finalPrice: 20, saved: 0, at: DateTime(2026, 6, 1)),
        _record(productId: 'leite', finalPrice: 5, saved: 0, at: DateTime(2026, 7, 2)),
      ];

      final result = ReportsAnalytics.compute(records: records, sessions: const [], now: DateTime(2026, 7, 15));

      expect(result.topProducts.first.productId, 'arroz');
      expect(result.topProducts.first.purchaseCount, 2);
    });

    test('gasto por categoria agrupa e ordena decrescente', () {
      final records = [
        _record(productId: 'arroz', finalPrice: 20, saved: 0, at: DateTime(2026, 7, 1)),
        _record(productId: 'feijao', finalPrice: 8, saved: 0, at: DateTime(2026, 7, 1)),
        _record(productId: 'sabao', finalPrice: 15, saved: 0, at: DateTime(2026, 7, 1)),
      ];
      final categoryLookup = {'arroz': 'graos', 'feijao': 'graos', 'sabao': 'limpeza'};

      final result = ReportsAnalytics.compute(
        records: records,
        sessions: const [],
        productIdToCategoryId: categoryLookup,
        now: DateTime(2026, 7, 15),
      );

      expect(result.spendByCategory.first.categoryId, 'graos');
      expect(result.spendByCategory.first.amount, 28);
      expect(result.spendByCategory.last.categoryId, 'limpeza');
    });
  });
}
