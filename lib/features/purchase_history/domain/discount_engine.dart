import 'discount.dart';

class DiscountCalculationResult {
  const DiscountCalculationResult({
    required this.originalTotal,
    required this.finalPrice,
    required this.effectivePricePerUnit,
    required this.savingsAmount,
  });

  /// `originalUnitPrice * quantity`, sem nenhum desconto.
  final double originalTotal;

  /// Quanto foi efetivamente pago no total, depois de todos os descontos.
  final double finalPrice;

  /// `finalPrice / quantity` — inclui unidades "grátis" de um compre-leve no
  /// denominador, porque é isso que se compara com o histórico de preços.
  final double effectivePricePerUnit;

  final double savingsAmount;
}

/// Calculadora determinística de preço com desconto — nunca usa IA para
/// comparar ou calcular preços, só aritmética (regra de negócio inegociável
/// do NickMarket). Descontos empilham na ordem em que aparecem na lista.
class DiscountEngine {
  const DiscountEngine._();

  static DiscountCalculationResult calculate({
    required double originalUnitPrice,
    required double quantity,
    List<Discount> discounts = const [],
  }) {
    final originalTotal = originalUnitPrice * quantity;

    var unitPrice = originalUnitPrice;
    var chargedQuantity = quantity;

    for (final discount in discounts) {
      switch (discount.kind) {
        case DiscountKind.percentage:
          unitPrice *= (1 - discount.value / 100).clamp(0, 1);
        case DiscountKind.fixedAmount:
          unitPrice = (unitPrice - discount.value).clamp(0, double.infinity);
        case DiscountKind.buyXGetY:
          final groupSize = discount.buyQuantity! + discount.getFreeQuantity!;
          final fullGroups = (quantity / groupSize).floor();
          final freeUnits = fullGroups * discount.getFreeQuantity!;
          chargedQuantity = (chargedQuantity - freeUnits).clamp(0, quantity);
      }
    }

    final finalPrice = unitPrice * chargedQuantity;
    final effectivePricePerUnit = quantity == 0 ? 0.0 : finalPrice / quantity;

    return DiscountCalculationResult(
      originalTotal: originalTotal,
      finalPrice: finalPrice,
      effectivePricePerUnit: effectivePricePerUnit,
      savingsAmount: originalTotal - finalPrice,
    );
  }
}
