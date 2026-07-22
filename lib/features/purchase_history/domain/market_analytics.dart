import '../../shopping_session/domain/entities/shopping_session.dart';
import 'entities/purchase_record.dart';

class CategoryPriceComparison {
  const CategoryPriceComparison({required this.categoryId, required this.percentDiffVsGlobal});
  final String categoryId;

  /// Negativo = mais barato aqui do que a média geral do household; positivo
  /// = mais caro.
  final double percentDiffVsGlobal;
}

class MarketAnalytics {
  const MarketAnalytics({
    required this.visits,
    required this.avgTicket,
    required this.avgSavings,
    required this.productsRegistered,
    required this.categoryComparisons,
  });

  final int visits;
  final double avgTicket;
  final double avgSavings;
  final int productsRegistered;

  /// Ordenado do mais barato (mais negativo) pro mais caro (mais positivo)
  /// em relação à média do household inteiro.
  final List<CategoryPriceComparison> categoryComparisons;

  static const empty = MarketAnalytics(
    visits: 0,
    avgTicket: 0,
    avgSavings: 0,
    productsRegistered: 0,
    categoryComparisons: [],
  );

  static MarketAnalytics compute({
    required List<ShoppingSession> sessionsAtMarket,
    required List<PurchaseRecord> recordsAtMarket,
    required List<PurchaseRecord> householdRecords,
    required Map<String, String?> productIdToCategoryId,
  }) {
    final realSessions = sessionsAtMarket.where((s) => s.itemCount > 0).toList();
    final visits = realSessions.length;
    final avgTicket = realSessions.isEmpty
        ? 0.0
        : realSessions.map((s) => s.totalSpent).reduce((a, b) => a + b) / realSessions.length;
    final avgSavings = realSessions.isEmpty
        ? 0.0
        : realSessions.map((s) => s.totalSaved).reduce((a, b) => a + b) / realSessions.length;
    final productsRegistered = recordsAtMarket.map((r) => r.productId).toSet().length;

    final localByCategory = _avgPricePerCategory(recordsAtMarket, productIdToCategoryId);
    final globalByCategory = _avgPricePerCategory(householdRecords, productIdToCategoryId);

    final comparisons = <CategoryPriceComparison>[];
    for (final entry in localByCategory.entries) {
      final globalAvg = globalByCategory[entry.key];
      if (globalAvg == null || globalAvg == 0) continue;
      comparisons.add(
        CategoryPriceComparison(
          categoryId: entry.key,
          percentDiffVsGlobal: (entry.value - globalAvg) / globalAvg * 100,
        ),
      );
    }
    comparisons.sort((a, b) => a.percentDiffVsGlobal.compareTo(b.percentDiffVsGlobal));

    return MarketAnalytics(
      visits: visits,
      avgTicket: avgTicket,
      avgSavings: avgSavings,
      productsRegistered: productsRegistered,
      categoryComparisons: comparisons,
    );
  }

  static Map<String, double> _avgPricePerCategory(
    List<PurchaseRecord> records,
    Map<String, String?> productIdToCategoryId,
  ) {
    final byCategory = <String, List<double>>{};
    for (final r in records) {
      final categoryId = productIdToCategoryId[r.productId];
      if (categoryId == null) continue;
      byCategory.putIfAbsent(categoryId, () => []).add(r.effectivePricePerUnit);
    }
    return byCategory.map((k, v) => MapEntry(k, v.reduce((a, b) => a + b) / v.length));
  }
}
