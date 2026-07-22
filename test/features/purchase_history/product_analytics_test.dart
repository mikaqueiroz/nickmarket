import 'package:flutter_test/flutter_test.dart';
import 'package:nickmarket/features/purchase_history/domain/entities/purchase_record.dart';
import 'package:nickmarket/features/purchase_history/domain/product_analytics.dart';

PurchaseRecord _record({
  required double price,
  required String marketId,
  required String marketName,
  required DateTime at,
}) {
  return PurchaseRecord(
    id: 'p-$marketId-${at.millisecondsSinceEpoch}',
    productId: 'arroz',
    productName: 'Arroz Tio João 5kg',
    marketId: marketId,
    marketName: marketName,
    originalPrice: price,
    quantity: 1,
    unit: 'un',
    finalPrice: price,
    effectivePricePerUnit: price,
    savingsAmount: 0,
    purchasedBy: 'nick-uid',
    purchasedAt: at,
  );
}

void main() {
  group('ProductAnalytics', () {
    test('histórico vazio retorna ProductAnalytics.empty', () {
      final result = ProductAnalytics.compute([]);
      expect(result.purchaseCount, 0);
      expect(result.minPrice, isNull);
    });

    test('min/max/média/última compra e mercado mais barato/caro', () {
      final now = DateTime(2026, 7, 20);
      final records = [
        _record(price: 22.10, marketId: 'atacadao', marketName: 'Atacadão', at: now.subtract(const Duration(days: 40))),
        _record(price: 24.80, marketId: 'extra', marketName: 'Extra', at: now.subtract(const Duration(days: 20))),
        _record(price: 27.50, marketId: 'carrefour', marketName: 'Carrefour', at: now.subtract(const Duration(days: 5))),
      ];

      final result = ProductAnalytics.compute(records, now: now);

      expect(result.minPrice, 22.10);
      expect(result.maxPrice, 27.50);
      expect(result.avgPrice, closeTo((22.10 + 24.80 + 27.50) / 3, 0.001));
      expect(result.purchaseCount, 3);
      expect(result.lastPrice, 27.50);
      expect(result.lastMarketName, 'Carrefour');
      expect(result.cheapestMarket!.marketName, 'Atacadão');
      expect(result.mostExpensiveMarket!.marketName, 'Carrefour');
    });

    test('timeline vem ordenada por data crescente', () {
      final now = DateTime(2026, 7, 20);
      final records = [
        _record(price: 27.50, marketId: 'c', marketName: 'C', at: now.subtract(const Duration(days: 5))),
        _record(price: 22.10, marketId: 'a', marketName: 'A', at: now.subtract(const Duration(days: 40))),
      ];

      final result = ProductAnalytics.compute(records, now: now);

      expect(result.timeline.first.effectivePricePerUnit, 22.10);
      expect(result.timeline.last.effectivePricePerUnit, 27.50);
    });

    test('tendência: preço subindo nos últimos 30 dias dá trend positivo', () {
      final now = DateTime(2026, 7, 20);
      final records = [
        // 30-60 dias atrás: média 20
        _record(price: 20, marketId: 'a', marketName: 'A', at: now.subtract(const Duration(days: 45))),
        // últimos 30 dias: média 24 -> alta de 20%
        _record(price: 24, marketId: 'a', marketName: 'A', at: now.subtract(const Duration(days: 10))),
      ];

      final result = ProductAnalytics.compute(records, now: now);

      expect(result.trendPercent30d, closeTo(20, 0.01));
    });

    test('tendência é nula sem histórico suficiente pra comparar', () {
      final now = DateTime(2026, 7, 20);
      final records = [_record(price: 20, marketId: 'a', marketName: 'A', at: now.subtract(const Duration(days: 5)))];

      final result = ProductAnalytics.compute(records, now: now);

      expect(result.trendPercent30d, isNull);
    });
  });
}
