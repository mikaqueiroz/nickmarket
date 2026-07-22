import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/repositories/shopping_list_repository.dart';
import '../models/shopping_item_model.dart';
import '../models/shopping_list_model.dart';

class ShoppingListRepositoryImpl implements ShoppingListRepository {
  ShoppingListRepositoryImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _lists(String householdId) =>
      _firestore.collection('households').doc(householdId).collection('shoppingLists');

  CollectionReference<Map<String, dynamic>> _items(String householdId, String listId) =>
      _lists(householdId).doc(listId).collection('items');

  @override
  Stream<List<ShoppingList>> watchLists(String householdId) {
    return _lists(householdId).where('archived', isEqualTo: false).snapshots().map(
      (snap) => snap.docs.map((doc) => ShoppingListModel.fromDoc(doc).toEntity()).toList(),
    );
  }

  @override
  Future<Result<ShoppingList>> createList(
    String householdId, {
    required String name,
    required String createdBy,
  }) async {
    try {
      final now = FieldValue.serverTimestamp();
      final docRef = await _lists(householdId).add({
        'name': name,
        'createdBy': createdBy,
        'archived': false,
        'createdAt': now,
        'updatedAt': now,
      });
      return Result.ok(ShoppingList(id: docRef.id, name: name, createdBy: createdBy, archived: false));
    } on FirebaseException catch (e) {
      return Result.err(_mapFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> deleteList(String householdId, String listId) async {
    try {
      final items = await _items(householdId, listId).get();
      final batch = _firestore.batch();
      for (final doc in items.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(_lists(householdId).doc(listId));
      await batch.commit();
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(_mapFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Stream<List<ShoppingItem>> watchItems(String householdId, String listId) {
    return _items(householdId, listId).orderBy('order').snapshots().map(
      (snap) => snap.docs.map((doc) => ShoppingItemModel.fromDoc(doc).toEntity()).toList(),
    );
  }

  @override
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
  }) async {
    try {
      final now = FieldValue.serverTimestamp();
      await _items(householdId, listId).add({
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'priority': priorityToString(priority),
        'categoryId': categoryId,
        'note': note,
        // Novos itens vão pro fim: um timestamp é sempre maior que qualquer
        // `order` inteiro reescrito por um reorder anterior, sem precisar
        // de uma leitura extra pra saber o maior order atual.
        'order': DateTime.now().millisecondsSinceEpoch.toDouble(),
        'addedBy': addedBy,
        'purchased': false,
        'createdAt': now,
        'updatedAt': now,
      });
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(_mapFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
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
  }) async {
    try {
      final priorityString = priority == null ? null : priorityToString(priority);
      await _items(householdId, listId).doc(itemId).update({
        'name': ?name,
        'quantity': ?quantity,
        'unit': ?unit,
        'priority': ?priorityString,
        'categoryId': ?categoryId,
        'note': ?note,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(_mapFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> deleteItem(String householdId, String listId, String itemId) async {
    try {
      await _items(householdId, listId).doc(itemId).delete();
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(_mapFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> reorderItems(
    String householdId,
    String listId,
    List<String> orderedItemIds,
  ) async {
    try {
      final batch = _firestore.batch();
      for (var i = 0; i < orderedItemIds.length; i++) {
        batch.update(_items(householdId, listId).doc(orderedItemIds[i]), {'order': i.toDouble()});
      }
      await batch.commit();
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(_mapFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> markAsPurchased(
    String householdId,
    String listId,
    String itemId, {
    required double registeredPrice,
    required String purchasedBy,
  }) async {
    try {
      await _items(householdId, listId).doc(itemId).update({
        'purchased': true,
        'registeredPrice': registeredPrice,
        'purchasedBy': purchasedBy,
        'purchasedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(_mapFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> unmarkAsPurchased(String householdId, String listId, String itemId) async {
    try {
      await _items(householdId, listId).doc(itemId).update({
        'purchased': false,
        'registeredPrice': FieldValue.delete(),
        'purchasedBy': FieldValue.delete(),
        'purchasedAt': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(_mapFailure(e));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  Failure _mapFailure(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return const PermissionFailure();
      case 'unavailable':
        return const NetworkFailure();
      case 'not-found':
        return const NotFoundFailure();
      default:
        return UnknownFailure(e.message ?? 'Falha ao acessar a lista.');
    }
  }
}
