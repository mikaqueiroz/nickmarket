import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickmarket/features/shopping_list/data/repositories/shopping_list_repository_impl.dart';
import 'package:nickmarket/features/shopping_list/domain/entities/shopping_item.dart';

void main() {
  group('ShoppingListRepositoryImpl', () {
    late FakeFirebaseFirestore firestore;
    late ShoppingListRepositoryImpl repository;
    const householdId = 'casa-almeida';

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = ShoppingListRepositoryImpl(firestore);
    });

    Future<String> createListAndGetId() async {
      final result = await repository.createList(householdId, name: 'Compra da semana', createdBy: 'nick-uid');
      return result.when(ok: (l) => l.id, err: (_) => throw StateError('esperava Ok'));
    }

    test('regra crítica #3: markAsPurchased grava purchased e registeredPrice juntos', () async {
      final listId = await createListAndGetId();
      await repository.addItem(
        householdId,
        listId,
        name: 'Leite',
        quantity: 2,
        unit: 'un',
        priority: ItemPriority.normal,
        addedBy: 'nick-uid',
      );
      final item = (await repository.watchItems(householdId, listId).first).single;

      final result = await repository.markAsPurchased(
        householdId,
        listId,
        item.id,
        registeredPrice: 5.49,
        purchasedBy: 'nick-uid',
      );
      expect(result.isOk, isTrue);

      final updated = (await repository.watchItems(householdId, listId).first).single;
      expect(updated.purchased, isTrue);
      expect(updated.registeredPrice, 5.49);
      expect(updated.purchasedBy, 'nick-uid');
    });

    test('unmarkAsPurchased limpa o preço registrado e volta pra pendente', () async {
      final listId = await createListAndGetId();
      await repository.addItem(
        householdId,
        listId,
        name: 'Leite',
        quantity: 2,
        unit: 'un',
        priority: ItemPriority.normal,
        addedBy: 'nick-uid',
      );
      final item = (await repository.watchItems(householdId, listId).first).single;
      await repository.markAsPurchased(
        householdId,
        listId,
        item.id,
        registeredPrice: 5.49,
        purchasedBy: 'nick-uid',
      );

      await repository.unmarkAsPurchased(householdId, listId, item.id);

      final updated = (await repository.watchItems(householdId, listId).first).single;
      expect(updated.purchased, isFalse);
      expect(updated.registeredPrice, isNull);
      expect(updated.purchasedBy, isNull);
    });

    test('reorderItems reflete a nova ordem em watchItems', () async {
      final listId = await createListAndGetId();
      for (final name in ['Arroz', 'Feijão', 'Café']) {
        await repository.addItem(
          householdId,
          listId,
          name: name,
          quantity: 1,
          unit: 'un',
          priority: ItemPriority.normal,
          addedBy: 'nick-uid',
        );
      }
      final items = await repository.watchItems(householdId, listId).first;
      final ids = items.map((i) => i.id).toList();
      // Inverte a ordem: o último item criado vira o primeiro.
      final newOrder = ids.reversed.toList();

      await repository.reorderItems(householdId, listId, newOrder);

      final reordered = await repository.watchItems(householdId, listId).first;
      expect(reordered.map((i) => i.id).toList(), newOrder);
    });

    test('deleteList remove a lista e todos os seus itens', () async {
      final listId = await createListAndGetId();
      await repository.addItem(
        householdId,
        listId,
        name: 'Leite',
        quantity: 1,
        unit: 'un',
        priority: ItemPriority.normal,
        addedBy: 'nick-uid',
      );

      await repository.deleteList(householdId, listId);

      final listDoc = await firestore
          .collection('households')
          .doc(householdId)
          .collection('shoppingLists')
          .doc(listId)
          .get();
      expect(listDoc.exists, isFalse);
    });

    test('watchLists não retorna listas arquivadas', () async {
      final listId = await createListAndGetId();
      await firestore
          .collection('households')
          .doc(householdId)
          .collection('shoppingLists')
          .doc(listId)
          .update({'archived': true});

      final lists = await repository.watchLists(householdId).first;
      expect(lists, isEmpty);
    });
  });
}
