import 'package:flutter/material.dart';

import '../../../category/domain/entities/category.dart';
import '../../domain/entities/shopping_item.dart';

class AddEditItemResult {
  const AddEditItemResult({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.priority,
    this.categoryId,
    this.note,
  });

  final String name;
  final double quantity;
  final String unit;
  final ItemPriority priority;
  final String? categoryId;
  final String? note;
}

const _units = ['un', 'kg', 'L'];

Future<AddEditItemResult?> showAddEditItemSheet(
  BuildContext context, {
  required List<Category> categories,
  ShoppingItem? existing,
}) {
  final nameController = TextEditingController(text: existing?.name);
  final quantityController = TextEditingController(text: (existing?.quantity ?? 1).toString());
  final noteController = TextEditingController(text: existing?.note);
  var unit = existing?.unit ?? 'un';
  var priority = existing?.priority ?? ItemPriority.normal;
  var categoryId = existing?.categoryId;

  return showModalBottomSheet<AddEditItemResult>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 22,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existing == null ? 'Novo item' : 'Editar item',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameController,
                    autofocus: existing == null,
                    decoration: const InputDecoration(labelText: 'Nome do item'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: quantityController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Quantidade'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: unit,
                          decoration: const InputDecoration(labelText: 'Unidade'),
                          items: _units
                              .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                              .toList(),
                          onChanged: (v) => setState(() => unit = v ?? unit),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (categories.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: categoryId,
                      decoration: const InputDecoration(labelText: 'Categoria'),
                      items: categories
                          .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) => setState(() => categoryId = v),
                    ),
                  const SizedBox(height: 10),
                  SegmentedButton<ItemPriority>(
                    segments: const [
                      ButtonSegment(value: ItemPriority.normal, label: Text('Sem prioridade')),
                      ButtonSegment(value: ItemPriority.high, label: Text('Prioridade alta')),
                    ],
                    selected: {priority},
                    onSelectionChanged: (s) => setState(() => priority = s.first),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(labelText: 'Nota (opcional)'),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      final name = nameController.text.trim();
                      if (name.isEmpty) return;
                      final quantity = double.tryParse(quantityController.text.replaceAll(',', '.')) ?? 1;
                      Navigator.pop(
                        context,
                        AddEditItemResult(
                          name: name,
                          quantity: quantity,
                          unit: unit,
                          priority: priority,
                          categoryId: categoryId,
                          note: noteController.text.trim().isEmpty ? null : noteController.text.trim(),
                        ),
                      );
                    },
                    child: Text(existing == null ? 'Adicionar' : 'Salvar'),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
