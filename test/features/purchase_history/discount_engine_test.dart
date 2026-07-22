import 'package:flutter_test/flutter_test.dart';
import 'package:nickmarket/features/purchase_history/domain/discount.dart';
import 'package:nickmarket/features/purchase_history/domain/discount_engine.dart';

void main() {
  group('DiscountEngine', () {
    test('sem desconto: preço final igual ao original', () {
      final result = DiscountEngine.calculate(originalUnitPrice: 5.49, quantity: 4);

      expect(result.originalTotal, closeTo(21.96, 0.001));
      expect(result.finalPrice, closeTo(21.96, 0.001));
      expect(result.effectivePricePerUnit, closeTo(5.49, 0.001));
      expect(result.savingsAmount, closeTo(0, 0.001));
    });

    test('percentual: 15% de desconto no exemplo do protótipo', () {
      final result = DiscountEngine.calculate(
        originalUnitPrice: 5.49,
        quantity: 4,
        discounts: const [Discount.percentage(value: 15)],
      );

      expect(result.effectivePricePerUnit, closeTo(4.67, 0.01));
      expect(result.savingsAmount, closeTo(3.28, 0.02));
    });

    test('valor fixo: desconta um valor por unidade', () {
      final result = DiscountEngine.calculate(
        originalUnitPrice: 10,
        quantity: 3,
        discounts: const [Discount.fixedAmount(value: 2)],
      );

      expect(result.effectivePricePerUnit, 8);
      expect(result.finalPrice, 24);
      expect(result.savingsAmount, 6);
    });

    test('valor fixo maior que o preço não fica negativo', () {
      final result = DiscountEngine.calculate(
        originalUnitPrice: 5,
        quantity: 2,
        discounts: const [Discount.fixedAmount(value: 999)],
      );

      expect(result.finalPrice, 0);
      expect(result.effectivePricePerUnit, 0);
    });

    test('compre 2 leve 3: paga só pelas unidades não-grátis', () {
      final result = DiscountEngine.calculate(
        originalUnitPrice: 10,
        quantity: 6,
        discounts: const [Discount.buyXGetY(buy: 2, getFree: 1)],
      );

      // 6 unidades / grupo de 3 = 2 grupos completos, 2 unidades grátis.
      expect(result.finalPrice, 40); // paga 4 de 6
      expect(result.effectivePricePerUnit, closeTo(6.666, 0.01));
      expect(result.savingsAmount, 20);
    });

    test('compre 2 leve 3 com quantidade que não fecha grupo completo', () {
      final result = DiscountEngine.calculate(
        originalUnitPrice: 10,
        quantity: 4,
        discounts: const [Discount.buyXGetY(buy: 2, getFree: 1)],
      );

      // Só 1 grupo completo de 3 cabe em 4 unidades -> 1 unidade grátis.
      expect(result.finalPrice, 30);
    });

    test('múltiplos descontos simultâneos empilham na ordem', () {
      final result = DiscountEngine.calculate(
        originalUnitPrice: 20,
        quantity: 2,
        discounts: const [
          Discount.percentage(value: 10), // 20 -> 18
          Discount.fixedAmount(value: 3), // 18 -> 15
        ],
      );

      expect(result.effectivePricePerUnit, 15);
      expect(result.finalPrice, 30);
      expect(result.savingsAmount, 10);
    });

    test('rótulo do desconto (club/cupom/cashback) não afeta o cálculo', () {
      final club = DiscountEngine.calculate(
        originalUnitPrice: 10,
        quantity: 1,
        discounts: const [Discount.percentage(value: 20, label: DiscountLabel.club)],
      );
      final coupon = DiscountEngine.calculate(
        originalUnitPrice: 10,
        quantity: 1,
        discounts: const [Discount.percentage(value: 20, label: DiscountLabel.coupon)],
      );

      expect(club.finalPrice, coupon.finalPrice);
    });
  });
}
