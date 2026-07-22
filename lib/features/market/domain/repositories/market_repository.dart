import '../../../../core/error/result.dart';
import '../entities/market.dart';

abstract class MarketRepository {
  Stream<List<Market>> watchMarkets(String householdId);

  /// Cria o mercado se ainda não existir um com o mesmo nome (comparação
  /// case-insensitive) — evita duplicar "Extra" e "extra" por causa de
  /// digitação diferente entre membros do household.
  Future<Result<Market>> findOrCreateByName(String householdId, String name, {required String createdBy});
}
