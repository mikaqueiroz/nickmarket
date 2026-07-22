class ProductStats {
  const ProductStats({
    this.minPrice,
    this.maxPrice,
    this.avgPrice,
    this.lastPrice,
    this.lastMarketId,
    this.purchaseCount = 0,
  });

  final double? minPrice;
  final double? maxPrice;
  final double? avgPrice;
  final double? lastPrice;
  final String? lastMarketId;
  final int purchaseCount;
}

class Product {
  const Product({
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
}
