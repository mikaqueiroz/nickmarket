import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/nickmarket_theme_extension.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../household/presentation/providers/household_providers.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../photo_capture/domain/label_scan_result.dart';
import '../../../photo_capture/presentation/pages/scan_page.dart';
import '../../../purchase_history/domain/discount.dart';
import '../../../purchase_history/domain/discount_engine.dart';
import '../../domain/entities/shopping_session.dart';
import '../providers/shopping_session_providers.dart';

class ShoppingSessionPage extends ConsumerWidget {
  const ShoppingSessionPage({super.key, required this.householdId, required this.session});

  final String householdId;
  final ShoppingSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = theme.extension<NickMarketColors>()!;
    final activeSession = ref.watch(activeSessionProvider(householdId)).value ?? session;

    return Scaffold(
      appBar: AppBar(
        title: Text('Sessão · ${activeSession.marketName}'),
        actions: [
          TextButton(
            onPressed: () async {
              final user = ref.read(authStateProvider).value;
              await ref.read(shoppingSessionRepositoryProvider).completeSession(householdId, activeSession.id);

              final household = await ref.read(householdRepositoryProvider).watchHousehold(householdId).first;
              if (household != null && user != null) {
                final others = household.memberIds.where((id) => id != user.uid).toList();
                if (others.isNotEmpty) {
                  await ref
                      .read(notificationRepositoryProvider)
                      .notifyUsers(
                        others,
                        householdId: householdId,
                        type: NotificationType.sessionCompleted,
                        title: 'Sessão concluída',
                        body: 'Compra no ${activeSession.marketName} registrada: '
                            'R\$ ${activeSession.totalSpent.toStringAsFixed(2)}',
                      );
                }
              }

              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Concluir'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: tokens.palette.surface2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _SummaryStat(label: 'Gasto', value: 'R\$ ${activeSession.totalSpent.toStringAsFixed(2)}'),
                  _SummaryStat(
                    label: 'Economizado',
                    value: 'R\$ ${activeSession.totalSaved.toStringAsFixed(2)}',
                    color: tokens.palette.greenDeep,
                  ),
                  _SummaryStat(label: 'Itens', value: '${activeSession.itemCount}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _RegisterProductForm(householdId: householdId, session: activeSession),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value, style: theme.textTheme.titleMedium?.copyWith(color: color)),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

const _discountTypeLabels = {
  null: 'Sem desconto',
  DiscountKind.percentage: 'Percentual',
  DiscountKind.fixedAmount: 'Valor fixo',
  DiscountKind.buyXGetY: 'Compre X, leve Y',
};

class _RegisterProductForm extends ConsumerStatefulWidget {
  const _RegisterProductForm({required this.householdId, required this.session});
  final String householdId;
  final ShoppingSession session;

  @override
  ConsumerState<_RegisterProductForm> createState() => _RegisterProductFormState();
}

class _RegisterProductFormState extends ConsumerState<_RegisterProductForm> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _discountValueController = TextEditingController();
  final _buyController = TextEditingController(text: '2');
  final _getFreeController = TextEditingController(text: '1');

  DiscountKind? _discountKind;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _discountValueController.dispose();
    _buyController.dispose();
    _getFreeController.dispose();
    super.dispose();
  }

  double _num(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '.')) ?? 0;

  List<Discount> get _discounts {
    switch (_discountKind) {
      case null:
        return const [];
      case DiscountKind.percentage:
        return [Discount.percentage(value: _num(_discountValueController))];
      case DiscountKind.fixedAmount:
        return [Discount.fixedAmount(value: _num(_discountValueController))];
      case DiscountKind.buyXGetY:
        return [
          Discount.buyXGetY(
            buy: int.tryParse(_buyController.text) ?? 1,
            getFree: int.tryParse(_getFreeController.text) ?? 0,
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<NickMarketColors>()!;
    final originalPrice = _num(_priceController);
    final quantity = _num(_quantityController) == 0 ? 1.0 : _num(_quantityController);
    final preview = DiscountEngine.calculate(
      originalUnitPrice: originalPrice,
      quantity: quantity,
      discounts: _discounts,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Registrar produto', style: theme.textTheme.titleMedium)),
                TextButton.icon(
                  onPressed: _isSaving ? null : _scanLabel,
                  icon: const Text('📸'),
                  label: const Text('Fotografar'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome do produto'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
                    decoration: const InputDecoration(labelText: 'Preço original'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Quantidade'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<DiscountKind?>(
              initialValue: _discountKind,
              decoration: const InputDecoration(labelText: 'Tipo de desconto'),
              items: _discountTypeLabels.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: (v) => setState(() => _discountKind = v),
            ),
            if (_discountKind == DiscountKind.percentage || _discountKind == DiscountKind.fixedAmount) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _discountValueController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: _discountKind == DiscountKind.percentage ? 'Desconto (%)' : 'Desconto (R\$/un)',
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
            if (_discountKind == DiscountKind.buyXGetY) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _buyController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Compre'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _getFreeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Leve grátis'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            if (originalPrice > 0) ...[
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Preço efetivo', style: theme.textTheme.bodyMedium),
                  Text(
                    'R\$ ${preview.effectivePricePerUnit.toStringAsFixed(2)}',
                    style: tokens.priceStyle.copyWith(color: tokens.palette.greenDeep),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Você economiza', style: theme.textTheme.bodyMedium),
                  Text('R\$ ${preview.savingsAmount.toStringAsFixed(2)}', style: tokens.priceStyle),
                ],
              ),
              const SizedBox(height: 10),
            ],
            ElevatedButton(
              onPressed: _isSaving || _nameController.text.trim().isEmpty || originalPrice <= 0
                  ? null
                  : _save,
              child: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Salvar e adicionar próximo'),
            ),
          ],
        ),
      ),
    );
  }

  static final _numericPriceRegex = RegExp(r'\d{1,3}(?:\.\d{3})*,\d{2}');

  Future<void> _scanLabel() async {
    final result = await Navigator.of(context).push<LabelScanResult>(
      MaterialPageRoute(builder: (_) => const ScanPage()),
    );
    if (result == null) return;

    setState(() {
      if (result.productName != null) _nameController.text = result.productName!;
      if (result.price != null) {
        final match = _numericPriceRegex.firstMatch(result.price!);
        _priceController.text = match?.group(0) ?? result.price!;
      }
    });
  }

  Future<void> _save() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    setState(() => _isSaving = true);

    final household = await ref.read(householdRepositoryProvider).watchHousehold(widget.householdId).first;

    final result = await ref
        .read(registerPurchaseUseCaseProvider)
        .call(
          widget.householdId,
          sessionId: widget.session.id,
          productName: _nameController.text.trim(),
          marketId: widget.session.marketId,
          marketName: widget.session.marketName,
          originalPrice: _num(_priceController),
          quantity: _num(_quantityController) == 0 ? 1 : _num(_quantityController),
          unit: 'un',
          purchasedBy: user.uid,
          discounts: _discounts,
          householdMemberIds: household?.memberIds ?? const [],
        );

    if (!mounted) return;
    setState(() => _isSaving = false);
    result.when(
      ok: (_) {
        _nameController.clear();
        _priceController.clear();
        _quantityController.text = '1';
        _discountValueController.clear();
        setState(() => _discountKind = null);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Produto registrado!')));
      },
      err: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.message)));
      },
    );
  }
}
