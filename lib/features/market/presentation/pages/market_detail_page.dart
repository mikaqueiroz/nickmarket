import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/nickmarket_theme_extension.dart';
import '../../../category/presentation/providers/category_providers.dart';
import '../../../product/presentation/providers/product_providers.dart';
import '../../../purchase_history/domain/market_analytics.dart';
import '../../../purchase_history/presentation/providers/purchase_history_providers.dart';
import '../../../shopping_session/presentation/providers/shopping_session_providers.dart';
import '../../domain/entities/market.dart';

class MarketDetailPage extends ConsumerWidget {
  const MarketDetailPage({super.key, required this.householdId, required this.market});

  final String householdId;
  final Market market;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = theme.extension<NickMarketColors>()!;

    final sessions = ref.watch(marketSessionsProvider(MarketSessionsArg(householdId, market.id))).value;
    final recordsAtMarket = ref.watch(marketPurchaseHistoryProvider(MarketHistoryArg(householdId, market.id))).value;
    final householdRecords = ref.watch(householdPurchaseHistoryProvider(householdId)).value;
    final products = ref.watch(householdProductsProvider(householdId)).value;
    final categories = ref.watch(householdCategoriesProvider(householdId)).value ?? const [];

    if (sessions == null || recordsAtMarket == null || householdRecords == null || products == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final categoryLookup = {for (final p in products) p.id: p.categoryId};
    final categoryNames = {for (final c in categories) c.id: c.name};

    final analytics = MarketAnalytics.compute(
      sessionsAtMarket: sessions,
      recordsAtMarket: recordsAtMarket,
      householdRecords: householdRecords,
      productIdToCategoryId: categoryLookup,
    );

    final cheaper = analytics.categoryComparisons.where((c) => c.percentDiffVsGlobal < 0).take(3).toList();
    final pricier = analytics.categoryComparisons.reversed.where((c) => c.percentDiffVsGlobal > 0).take(3).toList();

    return Scaffold(
      appBar: AppBar(title: Text(market.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.4,
            children: [
              _StatCard(label: 'visitas', value: '${analytics.visits}'),
              _StatCard(label: 'ticket médio', value: 'R\$ ${analytics.avgTicket.toStringAsFixed(2)}'),
              _StatCard(
                label: 'economia média',
                value: 'R\$ ${analytics.avgSavings.toStringAsFixed(2)}',
                color: tokens.palette.greenDeep,
              ),
              _StatCard(label: 'produtos cadastrados', value: '${analytics.productsRegistered}'),
            ],
          ),
          const SizedBox(height: 16),
          if (cheaper.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Categorias mais baratas aqui', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ...cheaper.map(
                      (c) => _CategoryComparisonRow(
                        name: categoryNames[c.categoryId] ?? c.categoryId,
                        diff: c.percentDiffVsGlobal,
                        color: tokens.palette.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (pricier.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Categorias mais caras aqui', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ...pricier.map(
                      (c) => _CategoryComparisonRow(
                        name: categoryNames[c.categoryId] ?? c.categoryId,
                        diff: c.percentDiffVsGlobal,
                        color: tokens.palette.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _CategoryComparisonRow extends StatelessWidget {
  const _CategoryComparisonRow({required this.name, required this.diff, required this.color});
  final String name;
  final double diff;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: theme.textTheme.bodyMedium),
          Chip(
            label: Text(
              '${diff > 0 ? '+' : ''}${diff.toStringAsFixed(0)}% vs média',
              style: theme.textTheme.labelSmall?.copyWith(color: Colors.white),
            ),
            backgroundColor: color,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
