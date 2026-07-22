class Category {
  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.order,
  });

  final String id;
  final String name;

  /// Nome de um ícone Material Symbols (ex.: "local_grocery_store").
  final String icon;

  /// Cor em hex (ex.: "#3F7A5B"), usada nos chips da lista.
  final String color;
  final int order;
}
