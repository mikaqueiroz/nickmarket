import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../domain/label_scan_result.dart';
import '../domain/ocr_label_parser.dart';

/// Única porta de entrada da IA neste app: lê texto de uma foto, on-device
/// (ML Kit), e devolve só os 3 campos que a regra crítica #2 permite. Nunca
/// lê código de barras — não há nem uma dependência de barcode no projeto.
class TextRecognitionService {
  TextRecognitionService() : _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  final TextRecognizer _recognizer;

  Future<LabelScanResult> scanImage(String imagePath) async {
    final input = InputImage.fromFilePath(imagePath);
    final recognizedText = await _recognizer.processImage(input);
    final lines = recognizedText.blocks.expand((block) => block.lines).map((line) => line.text).toList();
    return OcrLabelParser.parse(lines);
  }

  void dispose() => _recognizer.close();
}
