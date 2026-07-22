import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/shopping_item.dart';

ItemPriority _priorityFromString(String? value) {
  return value == 'high' ? ItemPriority.high : ItemPriority.normal;
}

String priorityToString(ItemPriority priority) => priority == ItemPriority.high ? 'high' : 'normal';

class ShoppingItemModel {
  const ShoppingItemModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.priority,
    required this.order,
    required this.addedBy,
    required this.purchased,
    this.categoryId,
    this.note,
    this.registeredPrice,
    this.purchasedBy,
  });

  final String id;
  final String name;
  final double quantity;
  final String unit;
  final ItemPriority priority;
  final double order;
  final String addedBy;
  final String? categoryId;
  final String? note;
  final bool purchased;
  final double? registeredPrice;
  final String? purchasedBy;

  factory ShoppingItemModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ShoppingItemModel(
      id: doc.id,
      name: data['name'] as String,
      quantity: (data['quantity'] as num).toDouble(),
      unit: data['unit'] as String,
      priority: _priorityFromString(data['priority'] as String?),
      order: (data['order'] as num).toDouble(),
      addedBy: data['addedBy'] as String,
      categoryId: data['categoryId'] as String?,
      note: data['note'] as String?,
      purchased: data['purchased'] as bool? ?? false,
      registeredPrice: (data['registeredPrice'] as num?)?.toDouble(),
      purchasedBy: data['purchasedBy'] as String?,
    );
  }

  ShoppingItem toEntity() => ShoppingItem(
    id: id,
    name: name,
    quantity: quantity,
    unit: unit,
    priority: priority,
    order: order,
    addedBy: addedBy,
    categoryId: categoryId,
    note: note,
    purchased: purchased,
    registeredPrice: registeredPrice,
    purchasedBy: purchasedBy,
  );
}
