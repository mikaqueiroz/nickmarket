import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/shopping_list.dart';

class ShoppingListModel {
  const ShoppingListModel({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.archived,
  });

  final String id;
  final String name;
  final String createdBy;
  final bool archived;

  factory ShoppingListModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ShoppingListModel(
      id: doc.id,
      name: data['name'] as String,
      createdBy: data['createdBy'] as String,
      archived: data['archived'] as bool? ?? false,
    );
  }

  ShoppingList toEntity() =>
      ShoppingList(id: id, name: name, createdBy: createdBy, archived: archived);
}
