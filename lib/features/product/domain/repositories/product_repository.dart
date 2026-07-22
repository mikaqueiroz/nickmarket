import '../../../../core/error/result.dart';
import '../entities/product.dart';

abstract class ProductRepository {
  Stream<List<Product>> watchProducts(String householdId);

  Stream<Product?> watchProduct(String householdId, String productId);

  /// Encontra um produto pelo nome (case-insensitive) ou cria um novo — usado
  /// ao registrar uma compra sem passar por um catálogo pré-existente.
  Future<Result<Product>> findOrCreateByName(
    String householdId,
    String name, {
    required String unit,
    required String createdBy,
    String? categoryId,
  });

  /// Atualiza `stats` de forma incremental a partir de uma nova compra —
  /// chamado sempre junto da escrita em `purchaseHistory` (mesma transação).
  Future<Result<void>> registerPurchaseStats(
    String householdId,
    String productId, {
    required double effectivePricePerUnit,
    required String marketId,
  });
}
