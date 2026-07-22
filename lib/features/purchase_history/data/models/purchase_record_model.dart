import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/purchase_record.dart';

class PurchaseRecordModel {
  const PurchaseRecordModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.marketId,
    required this.marketName,
    required this.originalPrice,
    required this.quantity,
    required this.unit,
    required this.finalPrice,
    required this.effectivePricePerUnit,
    required this.savingsAmount,
    required this.purchasedBy,
    required this.purchasedAt,
    this.sessionId,
    this.listItemId,
  });

  final String id;
  final String productId;
  final String productName;
  final String marketId;
  final String marketName;
  final double originalPrice;
  final double quantity;
  final String unit;
  final double finalPrice;
  final double effectivePricePerUnit;
  final double savingsAmount;
  final String purchasedBy;
  final DateTime purchasedAt;
  final String? sessionId;
  final String? listItemId;

  factory PurchaseRecordModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final purchasedAt = data['purchasedAt'];
    return PurchaseRecordModel(
      id: doc.id,
      productId: data['productId'] as String,
      productName: data['productName'] as String,
      marketId: data['marketId'] as String,
      marketName: data['marketName'] as String,
      originalPrice: (data['originalPrice'] as num).toDouble(),
      quantity: (data['quantity'] as num).toDouble(),
      unit: data['unit'] as String,
      finalPrice: (data['finalPrice'] as num).toDouble(),
      effectivePricePerUnit: (data['effectivePricePerUnit'] as num).toDouble(),
      savingsAmount: (data['savingsAmount'] as num).toDouble(),
      purchasedBy: data['purchasedBy'] as String,
      // Logo após escrever, o servidor ainda não resolveu o FieldValue.serverTimestamp()
      // no snapshot local — cai aqui só nesse instante entre o `add()` e o próximo fetch.
      purchasedAt: purchasedAt is Timestamp ? purchasedAt.toDate() : DateTime.now(),
      sessionId: data['sessionId'] as String?,
      listItemId: data['listItemId'] as String?,
    );
  }

  PurchaseRecord toEntity() => PurchaseRecord(
    id: id,
    productId: productId,
    productName: productName,
    marketId: marketId,
    marketName: marketName,
    originalPrice: originalPrice,
    quantity: quantity,
    unit: unit,
    finalPrice: finalPrice,
    effectivePricePerUnit: effectivePricePerUnit,
    savingsAmount: savingsAmount,
    purchasedBy: purchasedBy,
    purchasedAt: purchasedAt,
    sessionId: sessionId,
    listItemId: listItemId,
  );
}
