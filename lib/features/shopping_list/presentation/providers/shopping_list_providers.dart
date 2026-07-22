import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../data/repositories/shopping_list_repository_impl.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/repositories/shopping_list_repository.dart';

final shoppingListRepositoryProvider = Provider<ShoppingListRepository>((ref) {
  return ShoppingListRepositoryImpl(ref.watch(firestoreProvider));
});

typedef _HouseholdArg = String;

final householdListsProvider = StreamProvider.family<List<ShoppingList>, _HouseholdArg>((ref, householdId) {
  return ref.watch(shoppingListRepositoryProvider).watchLists(householdId);
});

class ListItemsArg {
  const ListItemsArg(this.householdId, this.listId);
  final String householdId;
  final String listId;

  @override
  bool operator ==(Object other) =>
      other is ListItemsArg && other.householdId == householdId && other.listId == listId;

  @override
  int get hashCode => Object.hash(householdId, listId);
}

final listItemsProvider = StreamProvider.family<List<ShoppingItem>, ListItemsArg>((ref, arg) {
  return ref.watch(shoppingListRepositoryProvider).watchItems(arg.householdId, arg.listId);
});
