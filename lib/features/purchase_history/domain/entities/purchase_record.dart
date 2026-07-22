/// Um registro imutável no ledger de preços — nunca é editado depois de
/// criado (correções viram um novo registro, não um update).
class PurchaseRecord {
  const PurchaseRecord({
    required this.id,
    required this.productId,
    required this.productName,
    required this.marketId,
    required this.marketName,
    required this.originalPrice,
    required this.quantity,
    required this.unit,
    required this.finalPrice,
    required this.effectivePricePerUnit,
    required this.savingsAmount,
    required this.purchasedBy,
    required this.purchasedAt,
    this.sessionId,
    this.listItemId,
  });

  final String id;
  final String productId;
  final String productName;
  final String marketId;
  final String marketName;
  final double originalPrice;
  final double quantity;
  final String unit;
  final double finalPrice;
  final double effectivePricePerUnit;
  final double savingsAmount;
  final String purchasedBy;
  final DateTime purchasedAt;
  final String? sessionId;
  final String? listItemId;
}
