import '../../../../core/error/result.dart';
import '../discount.dart';
import '../entities/purchase_record.dart';

abstract class PurchaseHistoryRepository {
  Stream<List<PurchaseRecord>> watchForProduct(String householdId, String productId);

  Stream<List<PurchaseRecord>> watchForMarket(String householdId, String marketId);

  /// Todo o histórico do household — usado pelos dashboards da Fase 5 para
  /// comparações entre mercados/categorias (ex.: "esta categoria está mais
  /// barata aqui do que a média geral").
  Stream<List<PurchaseRecord>> watchAll(String householdId);

  /// Grava um registro no ledger (nunca editado depois) e devolve o registro
  /// criado, já com o cálculo do [DiscountEngine] aplicado.
  Future<Result<PurchaseRecord>> record(
    String householdId, {
    required String productId,
    required String productName,
    required String marketId,
    required String marketName,
    required double originalPrice,
    required double quantity,
    required String unit,
    required String purchasedBy,
    List<Discount> discounts = const [],
    String? sessionId,
    String? listItemId,
  });
}
