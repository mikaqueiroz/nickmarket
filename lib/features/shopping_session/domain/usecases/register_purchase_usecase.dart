// Nomes de parâmetro sem "_" são mantidos de propósito na API pública deste
// construtor (4 dependências — positional ficaria ilegível no call site).
// ignore_for_file: prefer_initializing_formals
import '../../../../core/error/result.dart';
import '../../../product/domain/repositories/product_repository.dart';
import '../../../purchase_history/domain/discount.dart';
import '../../../purchase_history/domain/entities/purchase_record.dart';
import '../../../purchase_history/domain/repositories/purchase_history_repository.dart';
import '../../../shopping_list/domain/repositories/shopping_list_repository.dart';
import '../repositories/shopping_session_repository.dart';

/// Orquestra tudo que precisa acontecer ao registrar uma compra dentro de uma
/// sessão: encontrar/criar o produto, gravar o registro no histórico (motor
/// de descontos incluso), atualizar as estatísticas do produto e os totais
/// da sessão e, se a compra veio de um item de lista, marcá-lo como comprado
/// (regra crítica #3) com o preço efetivo já calculado.
///
/// Fica em `domain/usecases` — e não dentro de um repositório — porque
/// coordena quatro repositórios de features diferentes; nenhum deles sozinho
/// deveria conhecer os outros três.
class RegisterPurchaseUseCase {
  const RegisterPurchaseUseCase({
    required ProductRepository productRepository,
    required PurchaseHistoryRepository purchaseHistoryRepository,
    required ShoppingSessionRepository sessionRepository,
    required ShoppingListRepository shoppingListRepository,
  }) : _productRepository = productRepository,
       _purchaseHistoryRepository = purchaseHistoryRepository,
       _sessionRepository = sessionRepository,
       _shoppingListRepository = shoppingListRepository;

  final ProductRepository _productRepository;
  final PurchaseHistoryRepository _purchaseHistoryRepository;
  final ShoppingSessionRepository _sessionRepository;
  final ShoppingListRepository _shoppingListRepository;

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

    return Result.ok(record);
  }
}
