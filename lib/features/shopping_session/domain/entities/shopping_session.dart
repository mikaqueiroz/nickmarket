enum SessionStatus { active, completed }

class ShoppingSession {
  const ShoppingSession({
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
  final SessionStatus status;
  final double totalSpent;
  final double totalSaved;
  final int itemCount;
  final String? listId;
}
