import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/nickmarket_theme_extension.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../market/presentation/pages/markets_page.dart';
import '../../../market/presentation/providers/market_providers.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../product/presentation/pages/products_page.dart';
import '../../../reports/presentation/pages/reports_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../shopping_list/presentation/pages/shopping_lists_page.dart';
import '../../../shopping_session/presentation/pages/shopping_session_page.dart';
import '../../../shopping_session/presentation/providers/shopping_session_providers.dart';
import '../providers/household_providers.dart';

/// "Início" do household — Fase 2 adiciona o acesso às listas de compras;
/// o resto (dashboard com economia/receitas etc.) fica pra fases futuras.
class HouseholdHomePage extends ConsumerWidget {
  const HouseholdHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = theme.extension<NickMarketColors>()!;
    final household = ref.watch(activeHouseholdProvider).value;
    final user = ref.watch(authStateProvider).value;

    if (household == null || user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final unreadCount = ref.watch(unreadNotificationCountProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: Text(household.name),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                tooltip: 'Notificações',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => NotificationsPage(uid: user.uid)),
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: tokens.palette.red, shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Ajustes',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SettingsPage(uid: user.uid)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: tokens.palette.greenTint,
            child: ListTile(
              leading: Text('📝', style: const TextStyle(fontSize: 22)),
              title: const Text('Listas de compras'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ShoppingListsPage(householdId: household.id)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _SessionCard(householdId: household.id),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: ListTile(
                    leading: const Text('📦', style: TextStyle(fontSize: 22)),
                    title: const Text('Produtos'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ProductsPage(householdId: household.id)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: ListTile(
                    leading: const Text('🏪', style: TextStyle(fontSize: 22)),
                    title: const Text('Mercados'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => MarketsPage(householdId: household.id)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: ListTile(
                    leading: const Text('📊', style: TextStyle(fontSize: 22)),
                    title: const Text('Relatórios'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ReportsPage(householdId: household.id)),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Membros', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...household.members.map(
            (m) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: tokens.palette.greenTint,
                foregroundColor: tokens.palette.greenDeep,
                child: Text(m.displayName.isNotEmpty ? m.displayName[0].toUpperCase() : '?'),
              ),
              title: Text(m.displayName),
              subtitle: Text(m.role == 'admin' ? 'Admin' : 'Membro'),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Código de convite', style: tokens.eyebrowStyle),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(household.inviteCode, style: tokens.priceStyleLarge),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.copy),
                        tooltip: 'Copiar código',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: household.inviteCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Código copiado!')),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Sair do household?'),
                  content: Text('Você deixará de ver as listas e o histórico de "${household.name}".'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sair')),
                  ],
                ),
              );
              if (confirmed != true) return;
              await ref.read(householdRepositoryProvider).leaveHousehold(household.id, uid: user.uid);
              ref.read(activeHouseholdIdProvider.notifier).state = null;
            },
            style: OutlinedButton.styleFrom(foregroundColor: tokens.palette.red),
            child: const Text('Sair do household'),
          ),
        ],
      ),
    );
  }
}

class _SessionCard extends ConsumerWidget {
  const _SessionCard({required this.householdId});
  final String householdId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = Theme.of(context).extension<NickMarketColors>()!;
    final activeSession = ref.watch(activeSessionProvider(householdId)).value;

    if (activeSession != null) {
      return Card(
        color: tokens.palette.amberTint,
        child: ListTile(
          leading: const Text('🏪', style: TextStyle(fontSize: 22)),
          title: Text('Sessão em ${activeSession.marketName}'),
          subtitle: Text('${activeSession.itemCount} produtos registrados · continuar'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ShoppingSessionPage(householdId: householdId, session: activeSession),
            ),
          ),
        ),
      );
    }

    return Card(
      child: ListTile(
        leading: const Text('🏪', style: TextStyle(fontSize: 22)),
        title: const Text('Iniciar sessão de compras'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _startSession(context, ref),
      ),
    );
  }

  Future<void> _startSession(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final marketName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Em qual mercado?'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nome do mercado'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Iniciar'),
          ),
        ],
      ),
    );
    if (marketName == null || marketName.isEmpty) return;

    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final marketResult = await ref
        .read(marketRepositoryProvider)
        .findOrCreateByName(householdId, marketName, createdBy: user.uid);
    final market = marketResult.when(ok: (m) => m, err: (_) => null);
    if (market == null || !context.mounted) return;

    final sessionResult = await ref
        .read(shoppingSessionRepositoryProvider)
        .startSession(householdId, marketId: market.id, marketName: market.name);

    sessionResult.when(
      ok: (session) {
        if (!context.mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ShoppingSessionPage(householdId: householdId, session: session)),
        );
      },
      err: (failure) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.message)));
      },
    );
  }
}
