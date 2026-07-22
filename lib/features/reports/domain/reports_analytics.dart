import '../../purchase_history/domain/entities/purchase_record.dart';
import '../../shopping_session/domain/entities/shopping_session.dart';

class MonthlyAmount {
  const MonthlyAmount({required this.year, required this.month, required this.spent, required this.saved});
  final int year;
  final int month;
  final double spent;
  final double saved;
}

class TopProduct {
  const TopProduct({required this.productId, required this.productName, required this.purchaseCount});
  final String productId;
  final String productName;
  final int purchaseCount;
}

class CategorySpend {
  const CategorySpend({required this.categoryId, required this.amount});
  final String categoryId;
  final double amount;
}

class ReportsAnalytics {
  const ReportsAnalytics({
    required this.totalSpentThisMonth,
    required this.totalSavedThisMonth,
    required this.avgTicket,
    required this.monthlySpend,
    required this.spendByCategory,
    required this.topProducts,
  });

  final double totalSpentThisMonth;
  final double totalSavedThisMonth;
  final double avgTicket;

  /// Últimos meses com dados, em ordem cronológica crescente.
  final List<MonthlyAmount> monthlySpend;
  final List<CategorySpend> spendByCategory;

  /// Top 5 por número de compras, ordem decrescente.
  final List<TopProduct> topProducts;

  static const empty = ReportsAnalytics(
    totalSpentThisMonth: 0,
    totalSavedThisMonth: 0,
    avgTicket: 0,
    monthlySpend: [],
    spendByCategory: [],
    topProducts: [],
  );

  static ReportsAnalytics compute({
    required List<PurchaseRecord> records,
    required List<ShoppingSession> sessions,
    Map<String, String?> productIdToCategoryId = const {},
    DateTime? now,
    int monthsBack = 6,
  }) {
    if (records.isEmpty) return empty;
    final asOf = now ?? DateTime.now();

    final byMonth = <int, MonthlyAmount>{};
    for (var i = 0; i < monthsBack; i++) {
      final d = DateTime(asOf.year, asOf.month - i, 1);
      byMonth[d.year * 100 + d.month] = MonthlyAmount(year: d.year, month: d.month, spent: 0, saved: 0);
    }
    for (final r in records) {
      final key = r.purchasedAt.year * 100 + r.purchasedAt.month;
      final existing = byMonth[key];
      if (existing == null) continue;
      byMonth[key] = MonthlyAmount(
        year: existing.year,
        month: existing.month,
        spent: existing.spent + r.finalPrice,
        saved: existing.saved + r.savingsAmount,
      );
    }
    final monthlySpend = byMonth.values.toList()
      ..sort((a, b) => (a.year * 100 + a.month).compareTo(b.year * 100 + b.month));

    final thisMonthKey = asOf.year * 100 + asOf.month;
    final thisMonth = byMonth[thisMonthKey];

    final realSessions = sessions.where((s) => s.itemCount > 0).toList();
    final avgTicket = realSessions.isEmpty
        ? 0.0
        : realSessions.map((s) => s.totalSpent).reduce((a, b) => a + b) / realSessions.length;

    final categoryTotals = <String, double>{};
    for (final r in records) {
      final categoryId = productIdToCategoryId[r.productId];
      if (categoryId == null) continue;
      categoryTotals[categoryId] = (categoryTotals[categoryId] ?? 0) + r.finalPrice;
    }
    final spendByCategory = categoryTotals.entries.map((e) => CategorySpend(categoryId: e.key, amount: e.value)).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    final productCounts = <String, TopProduct>{};
    for (final r in records) {
      final existing = productCounts[r.productId];
      productCounts[r.productId] = TopProduct(
        productId: r.productId,
        productName: r.productName,
        purchaseCount: (existing?.purchaseCount ?? 0) + 1,
      );
    }
    final topProducts = productCounts.values.toList()
      ..sort((a, b) => b.purchaseCount.compareTo(a.purchaseCount));

    return ReportsAnalytics(
      totalSpentThisMonth: thisMonth?.spent ?? 0,
      totalSavedThisMonth: thisMonth?.saved ?? 0,
      avgTicket: avgTicket,
      monthlySpend: monthlySpend,
      spendByCategory: spendByCategory,
      topProducts: topProducts.take(5).toList(),
    );
  }
}
