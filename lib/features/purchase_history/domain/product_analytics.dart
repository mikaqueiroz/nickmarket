import 'entities/purchase_record.dart';

class PricePoint {
  const PricePoint(this.date, this.effectivePricePerUnit);
  final DateTime date;
  final double effectivePricePerUnit;
}

class MarketAveragePrice {
  const MarketAveragePrice({required this.marketId, required this.marketName, required this.avgPrice});
  final String marketId;
  final String marketName;
  final double avgPrice;
}

class ProductAnalytics {
  const ProductAnalytics({
    required this.minPrice,
    required this.maxPrice,
    required this.avgPrice,
    required this.lastPrice,
    required this.lastMarketName,
    required this.lastPurchaseAt,
    required this.purchaseCount,
    required this.trendPercent30d,
    required this.cheapestMarket,
    required this.mostExpensiveMarket,
    required this.avgPricePerMarket,
    required this.timeline,
  });

  final double? minPrice;
  final double? maxPrice;
  final double? avgPrice;
  final double? lastPrice;
  final String? lastMarketName;
  final DateTime? lastPurchaseAt;
  final int purchaseCount;

  /// null quando não há dados suficientes (menos de 30 dias de histórico
  /// anterior ao período recente) pra comparar.
  final double? trendPercent30d;

  final MarketAveragePrice? cheapestMarket;
  final MarketAveragePrice? mostExpensiveMarket;
  final List<MarketAveragePrice> avgPricePerMarket;
  final List<PricePoint> timeline;

  static const empty = ProductAnalytics(
    minPrice: null,
    maxPrice: null,
    avgPrice: null,
    lastPrice: null,
    lastMarketName: null,
    lastPurchaseAt: null,
    purchaseCount: 0,
    trendPercent30d: null,
    cheapestMarket: null,
    mostExpensiveMarket: null,
    avgPricePerMarket: [],
    timeline: [],
  );

  /// Deriva toda a análise a partir do ledger — nenhum campo aqui é
  /// denormalizado/armazenado; sempre recalculado do histórico, que é a
  /// fonte de verdade.
  static ProductAnalytics compute(List<PurchaseRecord> records, {DateTime? now}) {
    if (records.isEmpty) return empty;
    final asOf = now ?? DateTime.now();

    final sorted = List<PurchaseRecord>.from(records)..sort((a, b) => a.purchasedAt.compareTo(b.purchasedAt));
    final prices = sorted.map((r) => r.effectivePricePerUnit);
    final last = sorted.last;

    final byMarket = <String, List<PurchaseRecord>>{};
    for (final r in sorted) {
      byMarket.putIfAbsent(r.marketId, () => []).add(r);
    }
    final avgPerMarket =
        byMarket.entries.map((e) {
          final avg = e.value.map((r) => r.effectivePricePerUnit).reduce((a, b) => a + b) / e.value.length;
          return MarketAveragePrice(marketId: e.key, marketName: e.value.first.marketName, avgPrice: avg);
        }).toList()..sort((a, b) => a.avgPrice.compareTo(b.avgPrice));

    final recentCutoff = asOf.subtract(const Duration(days: 30));
    final priorCutoff = asOf.subtract(const Duration(days: 60));
    final recent = sorted.where((r) => r.purchasedAt.isAfter(recentCutoff));
    final prior = sorted.where((r) => r.purchasedAt.isAfter(priorCutoff) && !r.purchasedAt.isAfter(recentCutoff));
    double? trend;
    if (recent.isNotEmpty && prior.isNotEmpty) {
      final recentAvg = recent.map((r) => r.effectivePricePerUnit).reduce((a, b) => a + b) / recent.length;
      final priorAvg = prior.map((r) => r.effectivePricePerUnit).reduce((a, b) => a + b) / prior.length;
      trend = priorAvg == 0 ? null : (recentAvg - priorAvg) / priorAvg * 100;
    }

    return ProductAnalytics(
      minPrice: prices.reduce((a, b) => a < b ? a : b),
      maxPrice: prices.reduce((a, b) => a > b ? a : b),
      avgPrice: prices.reduce((a, b) => a + b) / prices.length,
      lastPrice: last.effectivePricePerUnit,
      lastMarketName: last.marketName,
      lastPurchaseAt: last.purchasedAt,
      purchaseCount: sorted.length,
      trendPercent30d: trend,
      cheapestMarket: avgPerMarket.isEmpty ? null : avgPerMarket.first,
      mostExpensiveMarket: avgPerMarket.isEmpty ? null : avgPerMarket.last,
      avgPricePerMarket: avgPerMarket,
      timeline: sorted.map((r) => PricePoint(r.purchasedAt, r.effectivePricePerUnit)).toList(),
    );
  }
}
