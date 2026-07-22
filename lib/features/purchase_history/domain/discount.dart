/// Categoria do desconto — só para exibição/relatório (ex.: "quanto economizei
/// via cashback este mês"). Não muda a matemática, exceto [DiscountKind].
enum DiscountLabel { club, coupon, cashback, promotional, other }

enum DiscountKind { percentage, fixedAmount, buyXGetY }

/// Um desconto aplicado a um item comprado. Vários podem ser combinados
/// (ver [DiscountEngine.calculate]) — cada um empilha sobre o resultado do
/// anterior, na ordem em que aparecem na lista.
class Discount {
  const Discount.percentage({required this.value, this.label = DiscountLabel.other})
    : kind = DiscountKind.percentage,
      buyQuantity = null,
      getFreeQuantity = null;

  const Discount.fixedAmount({required this.value, this.label = DiscountLabel.other})
    : kind = DiscountKind.fixedAmount,
      buyQuantity = null,
      getFreeQuantity = null;

  const Discount.buyXGetY({
    required int buy,
    required int getFree,
    this.label = DiscountLabel.promotional,
  }) : kind = DiscountKind.buyXGetY,
       value = 0,
       buyQuantity = buy,
       getFreeQuantity = getFree;

  final DiscountKind kind;
  final DiscountLabel label;

  /// Percentual (0-100) se [kind] for [DiscountKind.percentage]; valor em
  /// reais por unidade se for [DiscountKind.fixedAmount]; ignorado em
  /// [DiscountKind.buyXGetY].
  final double value;

  /// "Compre [buyQuantity], leve [buyQuantity]+[getFreeQuantity]".
  final int? buyQuantity;
  final int? getFreeQuantity;
}
