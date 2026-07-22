import '../../../../core/error/result.dart';
import '../entities/shopping_item.dart';
import '../entities/shopping_list.dart';

abstract class ShoppingListRepository {
  Stream<List<ShoppingList>> watchLists(String householdId);

  Future<Result<ShoppingList>> createList(String householdId, {required String name, required String createdBy});

  Future<Result<void>> deleteList(String householdId, String listId);

  Stream<List<ShoppingItem>> watchItems(String householdId, String listId);

  Future<Result<void>> addItem(
    String householdId,
    String listId, {
    required String name,
    required double quantity,
    required String unit,
    required ItemPriority priority,
    required String addedBy,
    String? categoryId,
    String? note,
  });

  Future<Result<void>> updateItem(
    String householdId,
    String listId,
    String itemId, {
    String? name,
    double? quantity,
    String? unit,
    ItemPriority? priority,
    String? categoryId,
    String? note,
  });

  Future<Result<void>> deleteItem(String householdId, String listId, String itemId);

  /// Reescreve o campo `order` dos itens na sequência dada (índice na lista =
  /// nova posição) — chamado depois de um drag-and-drop.
  Future<Result<void>> reorderItems(String householdId, String listId, List<String> orderedItemIds);

  /// Regra crítica #3: o único caminho para `purchased = true` passa por um
  /// `registeredPrice` obrigatório — Security Rules recusam qualquer outra forma.
  Future<Result<void>> markAsPurchased(
    String householdId,
    String listId,
    String itemId, {
    required double registeredPrice,
    required String purchasedBy,
  });

  /// Desfaz o check: volta pra pendente e limpa o preço registrado nesse item
  /// (o histórico de preço em si, quando existir, não é apagado — ver
  /// docs/firestore-schema.md).
  Future<Result<void>> unmarkAsPurchased(String householdId, String listId, String itemId);
}
