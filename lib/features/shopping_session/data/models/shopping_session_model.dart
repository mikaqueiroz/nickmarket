import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/shopping_session.dart';

class ShoppingSessionModel {
  const ShoppingSessionModel({
    required this.id,
    required this.marketId,
    required this.marketName,
    required this.status,
    required this.totalSpent,
    required this.totalSaved,
    required this.itemCount,
    this.listId,
  });

  final String id;
  final String marketId;
  final String marketName;
  final String status;
  final double totalSpent;
  final double totalSaved;
  final int itemCount;
  final String? listId;

  factory ShoppingSessionModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ShoppingSessionModel(
      id: doc.id,
      marketId: data['marketId'] as String,
      marketName: data['marketName'] as String,
      status: data['status'] as String,
      totalSpent: (data['totalSpent'] as num?)?.toDouble() ?? 0,
      totalSaved: (data['totalSaved'] as num?)?.toDouble() ?? 0,
      itemCount: (data['itemCount'] as num?)?.toInt() ?? 0,
      listId: data['listId'] as String?,
    );
  }

  ShoppingSession toEntity() => ShoppingSession(
    id: id,
    marketId: marketId,
    marketName: marketName,
    status: status == 'active' ? SessionStatus.active : SessionStatus.completed,
    totalSpent: totalSpent,
    totalSaved: totalSaved,
    itemCount: itemCount,
    listId: listId,
  );
}
