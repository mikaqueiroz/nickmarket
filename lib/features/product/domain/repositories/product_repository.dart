import '../../../../core/error/result.dart';
import '../entities/product.dart';

abstract class ProductRepository {
  Stream<List<Product>> watchProducts(String householdId);

  /// Paginado (sem tempo real) — usado pela tela de listagem de produtos,
  /// que pode crescer bastante ao longo do tempo. `startAfterName` é o nome
  /// do último produto já carregado (a lista é ordenada por nome).
  Future<List<Product>> fetchProductsPage(String householdId, {int limit = 20, String? startAfterName});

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
