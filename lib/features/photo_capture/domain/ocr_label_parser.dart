import 'label_scan_result.dart';

final _priceRegex = RegExp(r'R?\$?\s*\d{1,3}(?:\.\d{3})*,\d{2}');
final _perUnitHintRegex = RegExp(r'/\s*(kg|l|g|ml)\b|\bkg\b|\blitro\b', caseSensitive: false);

/// Extrai nome do produto, preço e preço por kg/L de um conjunto de linhas de
/// texto (tipicamente a saída do ML Kit Text Recognition sobre a foto de uma
/// etiqueta de gôndola ou embalagem). Puramente heurístico e determinístico —
/// nunca usa um modelo de IA para "adivinhar" preço, só para ler o texto da
/// imagem; a comparação/registro de preço em si é sempre aritmética simples
/// feita depois, sobre o texto que o usuário confirmou.
///
/// Não tenta ler nada além dos 3 campos (regra crítica #2): nenhuma outra
/// informação da etiqueta (marca, peso, código, texto promocional) é
/// extraída, mesmo que apareça nas linhas de entrada.
class OcrLabelParser {
  const OcrLabelParser._();

  static LabelScanResult parse(List<String> lines) {
    final cleanedLines = lines.map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    final priceCandidates = <String>[];
    final perUnitCandidates = <String>[];
    final nonPriceLines = <String>[];

    for (final line in cleanedLines) {
      final match = _priceRegex.firstMatch(line);
      if (match == null) {
        nonPriceLines.add(line);
        continue;
      }
      // Guarda a linha inteira (não só o número casado pelo regex) pra
      // preservar o sufixo de unidade quando ele existir, ex.: "R$ 18,90 / kg".
      if (_perUnitHintRegex.hasMatch(line)) {
        perUnitCandidates.add(line);
      } else {
        priceCandidates.add(line);
      }
    }

    // Se nenhuma linha de preço trouxe uma dica explícita de "por kg/L" mas
    // há dois valores de preço, assume o padrão comum de etiqueta: o
    // primeiro é o preço, o segundo é o preço por unidade.
    if (perUnitCandidates.isEmpty && priceCandidates.length >= 2) {
      perUnitCandidates.add(priceCandidates.removeLast());
    }

    final productName = _pickProductName(nonPriceLines);

    return LabelScanResult(
      productName: productName,
      price: priceCandidates.isEmpty ? null : priceCandidates.first,
      pricePerUnit: perUnitCandidates.isEmpty ? null : perUnitCandidates.first,
    );
  }

  static String? _pickProductName(List<String> nonPriceLines) {
    if (nonPriceLines.isEmpty) return null;

    String? best;
    var bestLetterCount = 0;
    for (final line in nonPriceLines) {
      final letterCount = line.runes.where((r) => String.fromCharCode(r).toLowerCase() != String.fromCharCode(r).toUpperCase()).length;
      if (letterCount > bestLetterCount) {
        bestLetterCount = letterCount;
        best = line;
      }
    }
    return best;
  }
}
