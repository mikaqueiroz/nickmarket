import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/nickmarket_theme_extension.dart';
import '../../../purchase_history/domain/product_analytics.dart';
import '../../../purchase_history/presentation/providers/purchase_history_providers.dart';
import '../../domain/entities/product.dart';

class ProductDetailPage extends ConsumerWidget {
  const ProductDetailPage({super.key, required this.householdId, required this.product});

  final String householdId;
  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final analyticsAsync = ref.watch(productAnalyticsProvider(ProductHistoryArg(householdId, product.id)));

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: analyticsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro ao carregar histórico: $error')),
        data: (analytics) {
          if (analytics.purchaseCount == 0) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Ainda não há histórico de preços para este produto.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            );
          }
          return _ProductAnalyticsView(analytics: analytics);
        },
      ),
    );
  }
}

class _ProductAnalyticsView extends StatelessWidget {
  const _ProductAnalyticsView({required this.analytics});
  final ProductAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<NickMarketColors>()!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Comprado ${analytics.purchaseCount} vezes', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.4,
          children: [
            _StatCard(
              label: 'menor preço histórico',
              value: 'R\$ ${analytics.minPrice!.toStringAsFixed(2)}',
              color: tokens.palette.greenDeep,
            ),
            _StatCard(
              label: 'maior preço histórico',
              value: 'R\$ ${analytics.maxPrice!.toStringAsFixed(2)}',
              color: tokens.palette.red,
            ),
            _StatCard(label: 'preço médio', value: 'R\$ ${analytics.avgPrice!.toStringAsFixed(2)}'),
            _StatCard(
              label: 'tendência (30d)',
              value: analytics.trendPercent30d == null
                  ? '—'
                  : '${analytics.trendPercent30d! > 0 ? '↑' : '↓'} ${analytics.trendPercent30d!.abs().toStringAsFixed(1)}%',
              color: analytics.trendPercent30d == null
                  ? null
                  : (analytics.trendPercent30d! > 0 ? tokens.palette.red : tokens.palette.greenDeep),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (analytics.timeline.length > 1)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Linha do tempo de preços', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 120,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineTouchData: const LineTouchData(enabled: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: [
                              for (var i = 0; i < analytics.timeline.length; i++)
                                FlSpot(i.toDouble(), analytics.timeline[i].effectivePricePerUnit),
                            ],
                            isCurved: true,
                            color: tokens.palette.green,
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(label: '🏆 Mercado mais barato', value: analytics.cheapestMarket?.marketName ?? '—'),
                _InfoRow(
                  label: '💸 Mercado mais caro',
                  value: analytics.mostExpensiveMarket?.marketName ?? '—',
                ),
                _InfoRow(
                  label: '🕓 Última compra',
                  value: 'R\$ ${analytics.lastPrice!.toStringAsFixed(2)} · ${analytics.lastMarketName}',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Preço médio por mercado', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: analytics.avgPricePerMarket.map((m) {
                final maxAvg = analytics.avgPricePerMarket.map((e) => e.avgPrice).reduce((a, b) => a > b ? a : b);
                final ratio = maxAvg == 0 ? 0.0 : m.avgPrice / maxAvg;
                final isCheapest = m.marketId == analytics.cheapestMarket?.marketId;
                final isMostExpensive = m.marketId == analytics.mostExpensiveMarket?.marketId;
                final barColor = isCheapest
                    ? tokens.palette.green
                    : (isMostExpensive ? tokens.palette.red : tokens.palette.amber);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(width: 78, child: Text(m.marketName, style: theme.textTheme.bodySmall)),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 9,
                            backgroundColor: tokens.palette.surface2,
                            color: barColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 60,
                        child: Text(
                          'R\$ ${m.avgPrice.toStringAsFixed(2)}',
                          textAlign: TextAlign.right,
                          style: tokens.priceStyle.copyWith(fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
