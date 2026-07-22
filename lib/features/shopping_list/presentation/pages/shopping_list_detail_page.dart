import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/nickmarket_theme_extension.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/presentation/providers/category_providers.dart';
import '../../domain/entities/shopping_item.dart';
import '../providers/shopping_list_providers.dart';
import '../widgets/add_edit_item_sheet.dart';
import '../widgets/price_capture_sheet.dart';

class ShoppingListDetailPage extends ConsumerWidget {
  const ShoppingListDetailPage({
    super.key,
    required this.householdId,
    required this.listId,
    required this.listName,
  });

  final String householdId;
  final String listId;
  final String listName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(listItemsProvider(ListItemsArg(householdId, listId)));
    final categoriesAsync = ref.watch(householdCategoriesProvider(householdId));
    final categories = categoriesAsync.value ?? const <Category>[];

    return Scaffold(
      appBar: AppBar(title: Text(listName)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addItem(context, ref, categories),
        child: const Icon(Icons.add),
      ),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro ao carregar itens: $error')),
        data: (items) {
          final pending = items.where((i) => !i.purchased).toList();
          final purchased = items.where((i) => i.purchased).toList();
          final high = pending.where((i) => i.priority == ItemPriority.high).toList()
            ..sort((a, b) => a.order.compareTo(b.order));
          final normal = pending.where((i) => i.priority == ItemPriority.normal).toList()
            ..sort((a, b) => a.order.compareTo(b.order));

          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Lista vazia — toque no "+" para adicionar o primeiro item.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: [
              if (high.isNotEmpty) ...[
                _SectionTitle('Prioridade alta'),
                _ReorderableItemGroup(
                  householdId: householdId,
                  listId: listId,
                  items: high,
                  categories: categories,
                ),
                const SizedBox(height: 18),
              ],
              if (normal.isNotEmpty) ...[
                _SectionTitle('Sem prioridade'),
                _ReorderableItemGroup(
                  householdId: householdId,
                  listId: listId,
                  items: normal,
                  categories: categories,
                ),
                const SizedBox(height: 18),
              ],
              if (purchased.isNotEmpty) ...[
                _SectionTitle('Comprados (${purchased.length})'),
                Card(
                  child: Column(
                    children: purchased
                        .map(
                          (item) => _ItemTile(
                            householdId: householdId,
                            listId: listId,
                            item: item,
                            categories: categories,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _addItem(BuildContext context, WidgetRef ref, List<Category> categories) async {
    final result = await showAddEditItemSheet(context, categories: categories);
    if (result == null) return;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    await ref
        .read(shoppingListRepositoryProvider)
        .addItem(
          householdId,
          listId,
          name: result.name,
          quantity: result.quantity,
          unit: result.unit,
          priority: result.priority,
          addedBy: user.uid,
          categoryId: result.categoryId,
          note: result.note,
        );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

class _ReorderableItemGroup extends ConsumerWidget {
  const _ReorderableItemGroup({
    required this.householdId,
    required this.listId,
    required this.items,
    required this.categories,
  });

  final String householdId;
  final String listId;
  final List<ShoppingItem> items;
  final List<Category> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        onReorderItem: (oldIndex, newIndex) {
          final reordered = List<ShoppingItem>.from(items);
          final moved = reordered.removeAt(oldIndex);
          reordered.insert(newIndex, moved);
          ref
              .read(shoppingListRepositoryProvider)
              .reorderItems(householdId, listId, reordered.map((i) => i.id).toList());
        },
        itemBuilder: (context, index) {
          final item = items[index];
          return _ItemTile(
            key: ValueKey(item.id),
            householdId: householdId,
            listId: listId,
            item: item,
            categories: categories,
          );
        },
      ),
    );
  }
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({
    super.key,
    required this.householdId,
    required this.listId,
    required this.item,
    required this.categories,
  });

  final String householdId;
  final String listId;
  final ShoppingItem item;
  final List<Category> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = theme.extension<NickMarketColors>()!;
    final categoryName = item.categoryId == null
        ? null
        : categories.where((c) => c.id == item.categoryId).map((c) => c.name).firstOrNull;

    final subtitleParts = <String>[];
    if (item.purchased) {
      subtitleParts.add('Registrado: R\$ ${item.registeredPrice!.toStringAsFixed(2).replaceAll('.', ',')}');
    } else {
      subtitleParts.add('Qtd: ${item.quantity.toStringAsFixed(item.quantity % 1 == 0 ? 0 : 1)} ${item.unit}');
      if (categoryName != null) subtitleParts.add(categoryName);
      if (item.note != null && item.note!.isNotEmpty) subtitleParts.add('"${item.note}"');
    }

    return ListTile(
      leading: Checkbox(
        value: item.purchased,
        activeColor: tokens.palette.green,
        onChanged: (_) => _handleCheck(context, ref),
      ),
      title: Text(
        item.name,
        style: item.purchased
            ? theme.textTheme.bodyLarge?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: tokens.palette.inkFaint,
              )
            : theme.textTheme.bodyLarge,
      ),
      subtitle: Text(subtitleParts.join(' · ')),
      trailing: item.purchased
          ? null
          : PopupMenuButton<String>(
              onSelected: (action) => _handleMenuAction(context, ref, action),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Editar')),
                PopupMenuItem(value: 'delete', child: Text('Excluir')),
              ],
            ),
    );
  }

  Future<void> _handleCheck(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(shoppingListRepositoryProvider);
    if (item.purchased) {
      await repo.unmarkAsPurchased(householdId, listId, item.id);
      return;
    }

    final price = await showPriceCaptureSheet(context, itemName: item.name);
    if (price == null) return;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    await repo.markAsPurchased(householdId, listId, item.id, registeredPrice: price, purchasedBy: user.uid);
  }

  Future<void> _handleMenuAction(BuildContext context, WidgetRef ref, String action) async {
    final repo = ref.read(shoppingListRepositoryProvider);
    if (action == 'delete') {
      await repo.deleteItem(householdId, listId, item.id);
      return;
    }
    final result = await showAddEditItemSheet(context, categories: categories, existing: item);
    if (result == null) return;
    await repo.updateItem(
      householdId,
      listId,
      item.id,
      name: result.name,
      quantity: result.quantity,
      unit: result.unit,
      priority: result.priority,
      categoryId: result.categoryId,
      note: result.note,
    );
  }
}
