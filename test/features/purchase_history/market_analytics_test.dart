import 'package:flutter_test/flutter_test.dart';
import 'package:nickmarket/features/purchase_history/domain/entities/purchase_record.dart';
import 'package:nickmarket/features/purchase_history/domain/market_analytics.dart';
import 'package:nickmarket/features/shopping_session/domain/entities/shopping_session.dart';

PurchaseRecord _record({
  required String productId,
  required double price,
  required String marketId,
  String marketName = 'Extra',
}) {
  return PurchaseRecord(
    id: 'r-$productId-$marketId-$price',
    productId: productId,
    productName: productId,
    marketId: marketId,
    marketName: marketName,
    originalPrice: price,
    quantity: 1,
    unit: 'un',
    finalPrice: price,
    effectivePricePerUnit: price,
    savingsAmount: 0,
    purchasedBy: 'nick-uid',
    purchasedAt: DateTime(2026, 7, 1),
  );
}

ShoppingSession _session({required String marketId, required double spent, required double saved, int items = 3}) {
  return ShoppingSession(
    id: 's-$marketId-$spent',
    marketId: marketId,
    marketName: 'Extra',
    status: SessionStatus.completed,
    totalSpent: spent,
    totalSaved: saved,
    itemCount: items,
  );
}

void main() {
  group('MarketAnalytics', () {
    test('sem sessões nem histórico retorna tudo zerado', () {
      final result = MarketAnalytics.compute(
        sessionsAtMarket: const [],
        recordsAtMarket: const [],
        householdRecords: const [],
        productIdToCategoryId: const {},
      );

      expect(result.visits, 0);
      expect(result.avgTicket, 0);
      expect(result.categoryComparisons, isEmpty);
    });

    test('visitas ignora sessões sem nenhum item registrado', () {
      final sessions = [
        _session(marketId: 'extra', spent: 90, saved: 10),
        _session(marketId: 'extra', spent: 86, saved: 14),
        _session(marketId: 'extra', spent: 0, saved: 0, items: 0), // abandonada
      ];

      final result = MarketAnalytics.compute(
        sessionsAtMarket: sessions,
        recordsAtMarket: const [],
        householdRecords: const [],
        productIdToCategoryId: const {},
      );

      expect(result.visits, 2);
      expect(result.avgTicket, closeTo(88, 0.01));
      expect(result.avgSavings, closeTo(12, 0.01));
    });

    test('produtos cadastrados conta produtos distintos comprados no mercado', () {
      final records = [
        _record(productId: 'leite', price: 5, marketId: 'extra'),
        _record(productId: 'leite', price: 5.2, marketId: 'extra'),
        _record(productId: 'arroz', price: 22, marketId: 'extra'),
      ];

      final result = MarketAnalytics.compute(
        sessionsAtMarket: const [],
        recordsAtMarket: records,
        householdRecords: records,
        productIdToCategoryId: const {},
      );

      expect(result.productsRegistered, 2);
    });

    test('categoria mais barata aqui do que a média do household', () {
      final categoryLookup = {'leite': 'laticinios', 'iogurte': 'laticinios'};
      final atMarket = [
        _record(productId: 'leite', price: 4.5, marketId: 'extra'), // 10% mais barato que a média (5.0)
      ];
      final household = [
        _record(productId: 'leite', price: 4.5, marketId: 'extra'),
        _record(productId: 'iogurte', price: 5.5, marketId: 'carrefour', marketName: 'Carrefour'),
      ];

      final result = MarketAnalytics.compute(
        sessionsAtMarket: const [],
        recordsAtMarket: atMarket,
        householdRecords: household,
        productIdToCategoryId: categoryLookup,
      );

      expect(result.categoryComparisons, hasLength(1));
      expect(result.categoryComparisons.single.categoryId, 'laticinios');
      expect(result.categoryComparisons.single.percentDiffVsGlobal, closeTo(-10, 0.01));
    });
  });
}
