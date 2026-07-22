import 'package:flutter_test/flutter_test.dart';
import 'package:nickmarket/features/photo_capture/domain/ocr_label_parser.dart';

void main() {
  group('OcrLabelParser', () {
    test('etiqueta com preço e preço/kg explícitos (exemplo do protótipo)', () {
      final result = OcrLabelParser.parse([
        'Filé de Frango Sadia 1kg',
        'R\$ 18,90',
        'R\$ 18,90 / kg',
      ]);

      expect(result.productName, 'Filé de Frango Sadia 1kg');
      expect(result.price, 'R\$ 18,90');
      expect(result.pricePerUnit, 'R\$ 18,90 / kg');
    });

    test('dois preços sem dica explícita: assume 1º=preço, 2º=por unidade', () {
      final result = OcrLabelParser.parse(['Arroz Tio João 5kg', '24,90', '4,98']);

      expect(result.productName, 'Arroz Tio João 5kg');
      expect(result.price, '24,90');
      expect(result.pricePerUnit, '4,98');
    });

    test('só um preço na etiqueta: pricePerUnit fica nulo', () {
      final result = OcrLabelParser.parse(['Café Melitta 500g', 'R\$ 12,30']);

      expect(result.productName, 'Café Melitta 500g');
      expect(result.price, 'R\$ 12,30');
      expect(result.pricePerUnit, isNull);
    });

    test('entrada vazia retorna resultado vazio', () {
      final result = OcrLabelParser.parse([]);

      expect(result.isEmpty, isTrue);
    });

    test('escolhe a linha com mais letras como nome do produto, ignorando ruído curto', () {
      final result = OcrLabelParser.parse([
        '###',
        'Leite Integral Piracanjuba 1L',
        'PROMO',
        'R\$ 5,49',
      ]);

      expect(result.productName, 'Leite Integral Piracanjuba 1L');
    });

    test('nunca extrai nada além dos 3 campos (sem código de barras/marca isolada)', () {
      final result = OcrLabelParser.parse([
        'Papel Higiênico Neve 12un',
        '7891234567890',
        'R\$ 24,90',
      ]);

      // O código de barras não é um preço (sem vírgula decimal) nem vira nome
      // do produto, porque a linha do nome tem mais letras.
      expect(result.productName, 'Papel Higiênico Neve 12un');
      expect(result.price, 'R\$ 24,90');
    });
  });
}
