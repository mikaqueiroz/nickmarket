import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/nickmarket_theme_extension.dart';
import '../../../category/presentation/providers/category_providers.dart';
import '../../domain/reports_analytics.dart';
import '../providers/reports_providers.dart';

const _monthNames = [
  '',
  'jan',
  'fev',
  'mar',
  'abr',
  'mai',
  'jun',
  'jul',
  'ago',
  'set',
  'out',
  'nov',
  'dez',
];

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key, required this.householdId});

  final String householdId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(reportsAnalyticsProvider(householdId));
    final categories = ref.watch(householdCategoriesProvider(householdId)).value ?? const [];
    final categoryNames = {for (final c in categories) c.id: c.name};

    return Scaffold(
      appBar: AppBar(title: const Text('Relatórios')),
      body: analyticsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro ao carregar relatórios: $error')),
        data: (analytics) {
          if (analytics.monthlySpend.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Ainda não há compras registradas para gerar relatórios.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }
          return _ReportsView(analytics: analytics, categoryNames: categoryNames);
        },
      ),
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView({required this.analytics, required this.categoryNames});
  final ReportsAnalytics analytics;
  final Map<String, String> categoryNames;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<NickMarketColors>()!;
    final maxMonthly = analytics.monthlySpend.map((m) => m.spent).fold<double>(0, (a, b) => a > b ? a : b);

    return ListView(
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
            _StatCard(label: 'gasto no mês', value: 'R\$ ${analytics.totalSpentThisMonth.toStringAsFixed(0)}'),
            _StatCard(
              label: 'economia no mês',
              value: 'R\$ ${analytics.totalSavedThisMonth.toStringAsFixed(0)}',
              color: tokens.palette.greenDeep,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Gasto mensal', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                SizedBox(
                  height: 130,
                  child: BarChart(
                    BarChartData(
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index >= analytics.monthlySpend.length) return const SizedBox();
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  _monthNames[analytics.monthlySpend[index].month],
                                  style: theme.textTheme.bodySmall,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      maxY: maxMonthly == 0 ? 1 : maxMonthly * 1.15,
                      barGroups: [
                        for (var i = 0; i < analytics.monthlySpend.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: analytics.monthlySpend[i].spent,
                                color: tokens.palette.green,
                                width: 16,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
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
        if (analytics.spendByCategory.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Distribuição por categoria', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 96,
                        height: 96,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 24,
                            sections: [
                              for (final c in analytics.spendByCategory.take(4))
                                PieChartSectionData(
                                  value: c.amount,
                                  color: _categoryColor(analytics.spendByCategory.indexOf(c), tokens),
                                  showTitle: false,
                                  radius: 16,
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final c in analytics.spendByCategory.take(4))
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      categoryNames[c.categoryId] ?? c.categoryId,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    Text(
                                      'R\$ ${c.amount.toStringAsFixed(0)}',
                                      style: tokens.priceStyle.copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        if (analytics.topProducts.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mais comprados', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ...analytics.topProducts.map(
                    (p) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(p.productName, style: theme.textTheme.bodyMedium)),
                          Text('${p.purchaseCount}x', style: tokens.priceStyle),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Color _categoryColor(int index, NickMarketColors tokens) {
    final palette = [tokens.palette.green, tokens.palette.amber, tokens.palette.red, tokens.palette.line];
    return palette[index % palette.length];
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
              style: theme.textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
