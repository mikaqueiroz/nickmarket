import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _categories(String householdId) =>
      _firestore.collection('households').doc(householdId).collection('categories');

  @override
  Stream<List<Category>> watchCategories(String householdId) {
    return _categories(householdId).orderBy('order').snapshots().map(
      (snap) => snap.docs.map((doc) => CategoryModel.fromDoc(doc).toEntity()).toList(),
    );
  }

  @override
  Future<Result<void>> seedDefaultsIfEmpty(String householdId) async {
    try {
      final existing = await _categories(householdId).limit(1).get();
      if (existing.docs.isNotEmpty) return const Result.ok(null);

      final batch = _firestore.batch();
      for (final category in defaultCategories) {
        batch.set(_categories(householdId).doc(), category.toMap());
      }
      await batch.commit();
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao criar categorias padrão.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }
}
