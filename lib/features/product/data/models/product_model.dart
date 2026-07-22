import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/product.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.unit,
    required this.stats,
    this.categoryId,
    this.favorite = false,
  });

  final String id;
  final String name;
  final String unit;
  final String? categoryId;
  final bool favorite;
  final ProductStats stats;

  factory ProductModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final stats = Map<String, dynamic>.from(data['stats'] as Map? ?? {});
    return ProductModel(
      id: doc.id,
      name: data['name'] as String,
      unit: data['unit'] as String,
      categoryId: data['categoryId'] as String?,
      favorite: data['favorite'] as bool? ?? false,
      stats: ProductStats(
        minPrice: (stats['minPrice'] as num?)?.toDouble(),
        maxPrice: (stats['maxPrice'] as num?)?.toDouble(),
        avgPrice: (stats['avgPrice'] as num?)?.toDouble(),
        lastPrice: (stats['lastPrice'] as num?)?.toDouble(),
        lastMarketId: stats['lastMarketId'] as String?,
        purchaseCount: (stats['purchaseCount'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  Product toEntity() =>
      Product(id: id, name: name, unit: unit, categoryId: categoryId, favorite: favorite, stats: stats);
}
