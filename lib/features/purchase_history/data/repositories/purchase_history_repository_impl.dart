import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/discount.dart';
import '../../domain/discount_engine.dart';
import '../../domain/entities/purchase_record.dart';
import '../../domain/repositories/purchase_history_repository.dart';
import '../models/purchase_record_model.dart';

String _discountTypeSummary(List<Discount> discounts) {
  if (discounts.isEmpty) return 'none';
  if (discounts.length > 1) return 'multiple';
  final d = discounts.single;
  if (d.label != DiscountLabel.other) return d.label.name;
  return d.kind == DiscountKind.buyXGetY ? 'buyXgetY' : d.kind.name;
}

Map<String, dynamic> _discountToMap(Discount d) => {
  'kind': d.kind.name,
  'label': d.label.name,
  'value': d.value,
  'buyQuantity': d.buyQuantity,
  'getFreeQuantity': d.getFreeQuantity,
};

class PurchaseHistoryRepositoryImpl implements PurchaseHistoryRepository {
  PurchaseHistoryRepositoryImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _history(String householdId) =>
      _firestore.collection('households').doc(householdId).collection('purchaseHistory');

  @override
  Stream<List<PurchaseRecord>> watchForProduct(String householdId, String productId) {
    return _history(householdId)
        .where('productId', isEqualTo: productId)
        .orderBy('purchasedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => PurchaseRecordModel.fromDoc(doc).toEntity()).toList());
  }

  @override
  Stream<List<PurchaseRecord>> watchForMarket(String householdId, String marketId) {
    return _history(householdId)
        .where('marketId', isEqualTo: marketId)
        .orderBy('purchasedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => PurchaseRecordModel.fromDoc(doc).toEntity()).toList());
  }

  @override
  Stream<List<PurchaseRecord>> watchAll(String householdId) {
    return _history(householdId).orderBy('purchasedAt', descending: true).snapshots().map(
      (snap) => snap.docs.map((doc) => PurchaseRecordModel.fromDoc(doc).toEntity()).toList(),
    );
  }

  @override
  Future<Result<PurchaseRecord>> record(
    String householdId, {
    required String productId,
    required String productName,
    required String marketId,
    required String marketName,
    required double originalPrice,
    required double quantity,
    required String unit,
    required String purchasedBy,
    List<Discount> discounts = const [],
    String? sessionId,
    String? listItemId,
  }) async {
    try {
      final calc = DiscountEngine.calculate(
        originalUnitPrice: originalPrice,
        quantity: quantity,
        discounts: discounts,
      );

      final docRef = await _history(householdId).add({
        'productId': productId,
        'productName': productName,
        'marketId': marketId,
        'marketName': marketName,
        'sessionId': sessionId,
        'listItemId': listItemId,
        'originalPrice': originalPrice,
        'quantity': quantity,
        'unit': unit,
        'discountType': _discountTypeSummary(discounts),
        'discounts': discounts.map(_discountToMap).toList(),
        'finalPrice': calc.finalPrice,
        'effectivePricePerUnit': calc.effectivePricePerUnit,
        'savingsAmount': calc.savingsAmount,
        'source': 'manual',
        'purchasedBy': purchasedBy,
        'purchasedAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      return Result.ok(
        PurchaseRecord(
          id: docRef.id,
          productId: productId,
          productName: productName,
          marketId: marketId,
          marketName: marketName,
          originalPrice: originalPrice,
          quantity: quantity,
          unit: unit,
          finalPrice: calc.finalPrice,
          effectivePricePerUnit: calc.effectivePricePerUnit,
          savingsAmount: calc.savingsAmount,
          purchasedBy: purchasedBy,
          purchasedAt: DateTime.now(),
          sessionId: sessionId,
          listItemId: listItemId,
        ),
      );
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao registrar a compra.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }
}
