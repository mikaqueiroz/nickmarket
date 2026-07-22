import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/nickmarket_theme_extension.dart';
import '../../../shopping_session/presentation/providers/shopping_session_providers.dart';
import '../../domain/entities/market.dart';
import '../providers/market_providers.dart';
import 'market_detail_page.dart';

class MarketsPage extends ConsumerWidget {
  const MarketsPage({super.key, required this.householdId});

  final String householdId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marketsAsync = ref.watch(householdMarketsProvider(householdId));

    return Scaffold(
      appBar: AppBar(title: const Text('Mercados')),
      body: marketsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro ao carregar mercados: $error')),
        data: (markets) {
          if (markets.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Nenhum mercado ainda — inicie uma sessão de compras pra cadastrar o primeiro.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }
          return _MarketsList(householdId: householdId, markets: markets);
        },
      ),
    );
  }
}

class _MarketsList extends ConsumerWidget {
  const _MarketsList({required this.householdId, required this.markets});
  final String householdId;
  final List<Market> markets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = theme.extension<NickMarketColors>()!;

    final tickets = <String, double>{};
    for (final market in markets) {
      final sessions = ref
          .watch(marketSessionsProvider(MarketSessionsArg(householdId, market.id)))
          .value
          ?.where((s) => s.itemCount > 0)
          .toList();
      if (sessions != null && sessions.isNotEmpty) {
        tickets[market.id] = sessions.map((s) => s.totalSpent).reduce((a, b) => a + b) / sessions.length;
      }
    }
    final cheapestId = tickets.isEmpty
        ? null
        : tickets.entries.reduce((a, b) => a.value <= b.value ? a : b).key;
    final priciestId = tickets.isEmpty
        ? null
        : tickets.entries.reduce((a, b) => a.value >= b.value ? a : b).key;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: markets.length,
      itemBuilder: (context, index) {
        final market = markets[index];
        final sessionsAsync = ref.watch(marketSessionsProvider(MarketSessionsArg(householdId, market.id)));
        final visits = sessionsAsync.value?.where((s) => s.itemCount > 0).length ?? 0;
        final ticket = tickets[market.id];

        String? tag;
        Color? tagColor;
        if (market.id == cheapestId && cheapestId != priciestId) {
          tag = 'mais barato';
          tagColor = tokens.palette.green;
        } else if (market.id == priciestId && cheapestId != priciestId) {
          tag = 'mais caro';
          tagColor = tokens.palette.red;
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Row(
              children: [
                Expanded(child: Text('🏪 ${market.name}')),
                if (tag != null)
                  Chip(
                    label: Text(tag, style: theme.textTheme.labelSmall?.copyWith(color: Colors.white)),
                    backgroundColor: tagColor,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            subtitle: Text(
              ticket == null ? '$visits visitas' : '$visits visitas · ticket médio R\$ ${ticket.toStringAsFixed(2)}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MarketDetailPage(householdId: householdId, market: market),
              ),
            ),
          ),
        );
      },
    );
  }
}
