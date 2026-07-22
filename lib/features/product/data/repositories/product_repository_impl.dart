import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _products(String householdId) =>
      _firestore.collection('households').doc(householdId).collection('products');

  @override
  Stream<List<Product>> watchProducts(String householdId) {
    return _products(householdId).orderBy('name').snapshots().map(
      (snap) => snap.docs.map((doc) => ProductModel.fromDoc(doc).toEntity()).toList(),
    );
  }

  @override
  Future<List<Product>> fetchProductsPage(
    String householdId, {
    int limit = 20,
    String? startAfterName,
  }) async {
    var query = _products(householdId).orderBy('name').limit(limit);
    if (startAfterName != null) {
      query = query.startAfter([startAfterName]);
    }
    final snap = await query.get();
    return snap.docs.map((doc) => ProductModel.fromDoc(doc).toEntity()).toList();
  }

  @override
  Stream<Product?> watchProduct(String householdId, String productId) {
    return _products(householdId).doc(productId).snapshots().map(
      (doc) => doc.exists ? ProductModel.fromDoc(doc).toEntity() : null,
    );
  }

  @override
  Future<Result<Product>> findOrCreateByName(
    String householdId,
    String name, {
    required String unit,
    required String createdBy,
    String? categoryId,
  }) async {
    try {
      final normalized = name.trim();
      final existing = await _products(
        householdId,
      ).where('normalizedName', isEqualTo: normalized.toLowerCase()).limit(1).get();
      if (existing.docs.isNotEmpty) {
        return Result.ok(ProductModel.fromDoc(existing.docs.first).toEntity());
      }

      final docRef = await _products(householdId).add({
        'name': normalized,
        'normalizedName': normalized.toLowerCase(),
        'unit': unit,
        'categoryId': categoryId,
        'favorite': false,
        'createdBy': createdBy,
        'createdAt': FieldValue.serverTimestamp(),
        'stats': {'purchaseCount': 0},
      });
      return Result.ok(
        Product(id: docRef.id, name: normalized, unit: unit, categoryId: categoryId, stats: const ProductStats()),
      );
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao acessar produtos.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> registerPurchaseStats(
    String householdId,
    String productId, {
    required double effectivePricePerUnit,
    required String marketId,
  }) async {
    try {
      // Get+update simples (não uma transaction): `stats.*` é um resumo
      // denormalizado só para exibição — a fonte de verdade é o registro
      // imutável em `purchaseHistory`. Na rara colisão de duas compras
      // simultâneas do mesmo produto, o próximo registro já autocorrige a
      // média; não vale a pena travar nisso.
      final docRef = _products(householdId).doc(productId);
      final snap = await docRef.get();
      final current = ProductModel.fromDoc(snap).stats;

      final newCount = current.purchaseCount + 1;
      final newAvg = current.avgPrice == null
          ? effectivePricePerUnit
          : (current.avgPrice! * current.purchaseCount + effectivePricePerUnit) / newCount;

      await docRef.update({
        'stats.purchaseCount': newCount,
        'stats.avgPrice': newAvg,
        'stats.lastPrice': effectivePricePerUnit,
        'stats.lastMarketId': marketId,
        'stats.minPrice': current.minPrice == null
            ? effectivePricePerUnit
            : (effectivePricePerUnit < current.minPrice! ? effectivePricePerUnit : current.minPrice),
        'stats.maxPrice': current.maxPrice == null
            ? effectivePricePerUnit
            : (effectivePricePerUnit > current.maxPrice! ? effectivePricePerUnit : current.maxPrice),
      });
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao atualizar estatísticas do produto.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }
}
