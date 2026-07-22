class ShoppingList {
  const ShoppingList({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.archived,
  });

  final String id;
  final String name;
  final String createdBy;
  final bool archived;
}
