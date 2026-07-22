import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Bottom sheet da regra crítica #3: é o único caminho na UI pra marcar um
/// item como comprado — não existe checkbox que pule direto pra `purchased`
/// sem passar por aqui (e mesmo que a UI tivesse um bug, o server recusaria).
/// Retorna o valor pago, ou `null` se o usuário cancelou.
Future<double?> showPriceCaptureSheet(BuildContext context, {required String itemName}) {
  final controller = TextEditingController();

  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 22,
          bottom: MediaQuery.of(context).viewInsets.bottom + 30,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text('REGISTRAR VALOR NO CARRINHO', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 4),
            Text(itemName, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
              decoration: const InputDecoration(labelText: 'Quanto você pagou?', hintText: 'R\$ 0,00'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final value = double.tryParse(controller.text.replaceAll(',', '.'));
                if (value == null || value <= 0) return;
                Navigator.pop(context, value);
              },
              child: const Text('Confirmar e marcar como comprado'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      );
    },
  );
}
