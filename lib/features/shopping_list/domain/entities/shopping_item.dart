enum ItemPriority { high, normal }

class ShoppingItem {
  const ShoppingItem({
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
  final String unit; // 'kg' | 'L' | 'un'
  final ItemPriority priority;
  final double order;
  final String addedBy;
  final String? categoryId;
  final String? note;

  /// Regra crítica #3: só é não-nulo quando [purchased] é `true` — o server
  /// (Security Rules) rejeita qualquer escrita que viole essa combinação.
  final bool purchased;
  final double? registeredPrice;
  final String? purchasedBy;
}
