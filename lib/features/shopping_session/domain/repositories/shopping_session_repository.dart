import '../../../../core/error/result.dart';
import '../entities/shopping_session.dart';

abstract class ShoppingSessionRepository {
  /// A sessão `active` do household, se houver uma em andamento (o app
  /// assume no máximo uma sessão ativa por household de cada vez).
  Stream<ShoppingSession?> watchActiveSession(String householdId);

  /// Todas as sessões (ativas ou concluídas) já feitas neste mercado — usado
  /// pelo dashboard do mercado (visitas, ticket médio, economia média).
  Stream<List<ShoppingSession>> watchForMarket(String householdId, String marketId);

  /// Todas as sessões do household, qualquer mercado — usada pelos relatórios
  /// gerais (ticket médio geral, frequência de compra).
  Stream<List<ShoppingSession>> watchAllSessions(String householdId);

  Future<Result<ShoppingSession>> startSession(
    String householdId, {
    required String marketId,
    required String marketName,
    String? listId,
  });

  Future<Result<void>> completeSession(String householdId, String sessionId);

  Future<Result<void>> addToTotals(
    String householdId,
    String sessionId, {
    required double spent,
    required double saved,
  });
}
