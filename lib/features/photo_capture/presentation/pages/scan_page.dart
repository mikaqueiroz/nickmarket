import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/label_scan_result.dart';
import '../providers/photo_capture_providers.dart';
import 'ocr_confirm_page.dart';

/// Fotografa a etiqueta de preço da gôndola ou a embalagem do produto — nunca
/// um leitor de código de barras (o app não tem essa funcionalidade em
/// nenhuma tela). Devolve um [LabelScanResult] já confirmado pelo usuário via
/// [OcrConfirmPage], ou `null` se ele cancelou em qualquer etapa.
class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  bool _isProcessing = false;

  Future<void> _captureAndScan() async {
    final picker = ImagePicker();
    final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (photo == null || !mounted) return;

    setState(() => _isProcessing = true);
    final scanResult = await ref.read(textRecognitionServiceProvider).scanImage(photo.path);
    if (!mounted) return;
    setState(() => _isProcessing = false);

    final confirmed = await Navigator.of(context).push<LabelScanResult>(
      MaterialPageRoute(
        builder: (_) => OcrConfirmPage(scanResult: scanResult, onRetake: () => Navigator.of(context).pop()),
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop(confirmed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Fotografar etiqueta')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.colorScheme.primary, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                'nome · preço · preço/kg',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Fotografe a etiqueta de preço da gôndola\nou o preço na embalagem do produto.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Text(
              'A IA lê apenas nome do produto, preço e preço por kg/L — nada de código de barras.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isProcessing ? null : _captureAndScan,
              child: _isProcessing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('📸 Capturar foto'),
            ),
          ],
        ),
      ),
    );
  }
}
