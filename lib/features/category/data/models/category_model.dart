import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/category.dart';

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.order,
  });

  final String id;
  final String name;
  final String icon;
  final String color;
  final int order;

  factory CategoryModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return CategoryModel(
      id: doc.id,
      name: data['name'] as String,
      icon: data['icon'] as String,
      color: data['color'] as String,
      order: (data['order'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap() => {'name': name, 'icon': icon, 'color': color, 'order': order};

  Category toEntity() => Category(id: id, name: name, icon: icon, color: color, order: order);
}

/// Seed inicial de categorias — o household pode editar/renomear depois; isto
/// é só um ponto de partida razoável pra família não começar com a lista vazia.
const defaultCategories = [
  CategoryModel(id: '', name: 'Hortifruti', icon: 'eco', color: '#3F7A5B', order: 0),
  CategoryModel(id: '', name: 'Laticínios', icon: 'egg', color: '#3F7A5B', order: 1),
  CategoryModel(id: '', name: 'Carnes', icon: 'kebab_dining', color: '#C1502E', order: 2),
  CategoryModel(id: '', name: 'Grãos e cereais', icon: 'rice_bowl', color: '#DD8F35', order: 3),
  CategoryModel(id: '', name: 'Bebidas', icon: 'local_bar', color: '#3F7A5B', order: 4),
  CategoryModel(id: '', name: 'Padaria', icon: 'bakery_dining', color: '#DD8F35', order: 5),
  CategoryModel(id: '', name: 'Limpeza', icon: 'cleaning_services', color: '#DD8F35', order: 6),
  CategoryModel(id: '', name: 'Higiene e beleza', icon: 'soap', color: '#3F7A5B', order: 7),
  CategoryModel(id: '', name: 'Outros', icon: 'category', color: '#6B7268', order: 8),
];
