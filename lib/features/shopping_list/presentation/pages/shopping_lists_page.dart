import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/nickmarket_theme_extension.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/shopping_list_providers.dart';
import 'shopping_list_detail_page.dart';

class ShoppingListsPage extends ConsumerWidget {
  const ShoppingListsPage({super.key, required this.householdId});

  final String householdId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.watch(householdListsProvider(householdId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listas de compras'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Nova lista',
            onPressed: () => _createList(context, ref),
          ),
        ],
      ),
      body: listsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro ao carregar listas: $error')),
        data: (lists) {
          if (lists.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Nenhuma lista ainda — toque em "+" para criar a primeira.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: lists.length,
            itemBuilder: (context, index) {
              final list = lists[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ShoppingListCard(householdId: householdId, listId: list.id, name: list.name),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _createList(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nova lista'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nome da lista'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Criar'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;

    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    await ref.read(shoppingListRepositoryProvider).createList(householdId, name: name, createdBy: user.uid);
  }
}

class _ShoppingListCard extends ConsumerWidget {
  const _ShoppingListCard({required this.householdId, required this.listId, required this.name});

  final String householdId;
  final String listId;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = theme.extension<NickMarketColors>()!;
    final itemsAsync = ref.watch(listItemsProvider(ListItemsArg(householdId, listId)));

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ShoppingListDetailPage(householdId: householdId, listId: listId, listName: name),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: itemsAsync.when(
            loading: () => Text(name, style: theme.textTheme.titleMedium),
            error: (_, _) => Text(name, style: theme.textTheme.titleMedium),
            data: (items) {
              final total = items.length;
              final done = items.where((i) => i.purchased).length;
              final progress = total == 0 ? 0.0 : done / total;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(name, style: theme.textTheme.titleMedium)),
                      Text('$done de $total itens', style: theme.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: tokens.palette.surface2,
                      color: tokens.palette.green,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
