// Nomes de parâmetro sem "_" são mantidos de propósito na API pública deste
// construtor (5 dependências — positional ficaria ilegível no call site).
// ignore_for_file: prefer_initializing_formals
import '../../../../core/error/result.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../notifications/domain/repositories/notification_repository.dart';
import '../../../product/domain/repositories/product_repository.dart';
import '../../../purchase_history/domain/discount.dart';
import '../../../purchase_history/domain/entities/purchase_record.dart';
import '../../../purchase_history/domain/repositories/purchase_history_repository.dart';
import '../../../shopping_list/domain/repositories/shopping_list_repository.dart';
import '../repositories/shopping_session_repository.dart';

/// Um preço é considerado uma "alta significativa" a partir de 15% acima da
/// média histórica do produto — abaixo disso é variação normal de mercado.
const _priceSpikeThreshold = 1.15;

/// Orquestra tudo que precisa acontecer ao registrar uma compra dentro de uma
/// sessão: encontrar/criar o produto, gravar o registro no histórico (motor
/// de descontos incluso), atualizar as estatísticas do produto e os totais
/// da sessão, notificar o household num novo mínimo histórico ou alta
/// significativa e, se a compra veio de um item de lista, marcá-lo como
/// comprado (regra crítica #3) com o preço efetivo já calculado.
///
/// Fica em `domain/usecases` — e não dentro de um repositório — porque
/// coordena repositórios de várias features diferentes; nenhum deles sozinho
/// deveria conhecer os outros.
class RegisterPurchaseUseCase {
  const RegisterPurchaseUseCase({
    required ProductRepository productRepository,
    required PurchaseHistoryRepository purchaseHistoryRepository,
    required ShoppingSessionRepository sessionRepository,
    required ShoppingListRepository shoppingListRepository,
    required NotificationRepository notificationRepository,
  }) : _productRepository = productRepository,
       _purchaseHistoryRepository = purchaseHistoryRepository,
       _sessionRepository = sessionRepository,
       _shoppingListRepository = shoppingListRepository,
       _notificationRepository = notificationRepository;

  final ProductRepository _productRepository;
  final PurchaseHistoryRepository _purchaseHistoryRepository;
  final ShoppingSessionRepository _sessionRepository;
  final ShoppingListRepository _shoppingListRepository;
  final NotificationRepository _notificationRepository;

  Future<Result<PurchaseRecord>> call(
    String householdId, {
    required String sessionId,
    required String productName,
    required String marketId,
    required String marketName,
    required double originalPrice,
    required double quantity,
    required String unit,
    required String purchasedBy,
    List<Discount> discounts = const [],
    String? categoryId,
    String? shoppingListId,
    String? listItemId,
    List<String> householdMemberIds = const [],
  }) async {
    final productResult = await _productRepository.findOrCreateByName(
      householdId,
      productName,
      unit: unit,
      createdBy: purchasedBy,
      categoryId: categoryId,
    );
    if (!productResult.isOk) {
      return Result.err(productResult.when(ok: (_) => throw StateError('unreachable'), err: (f) => f));
    }
    // Stats de ANTES desta compra — é a base de comparação pra saber se este
    // preço é um novo mínimo ou uma alta significativa.
    final product = productResult.when(ok: (p) => p, err: (_) => throw StateError('unreachable'));

    final recordResult = await _purchaseHistoryRepository.record(
      householdId,
      productId: product.id,
      productName: product.name,
      marketId: marketId,
      marketName: marketName,
      originalPrice: originalPrice,
      quantity: quantity,
      unit: unit,
      purchasedBy: purchasedBy,
      discounts: discounts,
      sessionId: sessionId,
      listItemId: listItemId,
    );
    if (!recordResult.isOk) return recordResult;
    final record = recordResult.when(ok: (r) => r, err: (_) => throw StateError('unreachable'));

    await _productRepository.registerPurchaseStats(
      householdId,
      product.id,
      effectivePricePerUnit: record.effectivePricePerUnit,
      marketId: marketId,
    );

    await _sessionRepository.addToTotals(
      householdId,
      sessionId,
      spent: record.finalPrice,
      saved: record.savingsAmount,
    );

    if (shoppingListId != null && listItemId != null) {
      await _shoppingListRepository.markAsPurchased(
        householdId,
        shoppingListId,
        listItemId,
        registeredPrice: record.effectivePricePerUnit,
        purchasedBy: purchasedBy,
      );
    }

    if (householdMemberIds.isNotEmpty) {
      final oldMin = product.stats.minPrice;
      final oldAvg = product.stats.avgPrice;
      final price = record.effectivePricePerUnit;
      if (oldMin != null && price < oldMin) {
        await _notificationRepository.notifyUsers(
          householdMemberIds,
          householdId: householdId,
          type: NotificationType.priceMin,
          title: 'Novo preço mínimo!',
          body: '${product.name} caiu para R\$ ${price.toStringAsFixed(2)} em $marketName',
        );
      } else if (oldAvg != null && price > oldAvg * _priceSpikeThreshold) {
        final percentAbove = ((price - oldAvg) / oldAvg * 100).round();
        await _notificationRepository.notifyUsers(
          householdMemberIds,
          householdId: householdId,
          type: NotificationType.priceSpike,
          title: 'Alta de preço',
          body: '${product.name} subiu $percentAbove% em $marketName',
        );
      }
    }

    return Result.ok(record);
  }
}
