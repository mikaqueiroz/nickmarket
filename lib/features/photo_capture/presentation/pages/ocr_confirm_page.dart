import 'package:flutter/material.dart';

import '../../domain/label_scan_result.dart';

/// Tela de confirmação obrigatória: nenhum valor lido da foto vai direto pro
/// registro de preço sem passar por aqui primeiro (regra crítica #2). Devolve
/// o resultado editado via `Navigator.pop`, ou `null` se o usuário cancelou.
class OcrConfirmPage extends StatefulWidget {
  const OcrConfirmPage({super.key, required this.scanResult, this.onRetake});

  final LabelScanResult scanResult;
  final VoidCallback? onRetake;

  @override
  State<OcrConfirmPage> createState() => _OcrConfirmPageState();
}

class _OcrConfirmPageState extends State<OcrConfirmPage> {
  late final _nameController = TextEditingController(text: widget.scanResult.productName);
  late final _priceController = TextEditingController(text: widget.scanResult.price);
  late final _pricePerUnitController = TextEditingController(text: widget.scanResult.pricePerUnit);

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _pricePerUnitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar leitura')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Chip(
              label: const Text('🤖 Lido da foto · revise antes de salvar'),
              backgroundColor: theme.colorScheme.secondaryContainer,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome do produto'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Preço'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _pricePerUnitController,
              decoration: const InputDecoration(labelText: 'Preço por kg/L'),
            ),
            const SizedBox(height: 14),
            Text(
              'Se algo saiu errado na leitura, corrija os campos antes de confirmar.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(
                LabelScanResult(
                  productName: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
                  price: _priceController.text.trim().isEmpty ? null : _priceController.text.trim(),
                  pricePerUnit: _pricePerUnitController.text.trim().isEmpty
                      ? null
                      : _pricePerUnitController.text.trim(),
                ),
              ),
              child: const Text('Confirmar e registrar'),
            ),
            const SizedBox(height: 10),
            if (widget.onRetake != null)
              OutlinedButton(
                onPressed: widget.onRetake,
                child: const Text('Tirar outra foto'),
              ),
          ],
        ),
      ),
    );
  }
}
