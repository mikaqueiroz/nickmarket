import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/nickmarket_theme_extension.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../shopping_list/presentation/pages/shopping_lists_page.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(household.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair da conta',
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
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
