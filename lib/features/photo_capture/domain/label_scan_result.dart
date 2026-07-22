/// Resultado bruto (texto, não número) da leitura de uma etiqueta/embalagem.
/// Regra crítica #2: a IA só preenche estes 3 campos — nunca marca, código
/// de barras, texto promocional ou qualquer outra coisa da foto. O usuário
/// sempre revisa/edita antes de confirmar (ver [OcrConfirmPage]).
class LabelScanResult {
  const LabelScanResult({this.productName, this.price, this.pricePerUnit});

  final String? productName;
  final String? price;
  final String? pricePerUnit;

  bool get isEmpty => productName == null && price == null && pricePerUnit == null;
}
