import '../../../../core/error/result.dart';
import '../entities/app_notification.dart';

abstract class NotificationRepository {
  Stream<List<AppNotification>> watchNotifications(String uid);

  /// Paginado (sem tempo real) — usado pela tela de listagem; o badge de não
  /// lidas continua usando [watchNotifications] pra atualizar na hora.
  Future<List<AppNotification>> fetchNotificationsPage(
    String uid, {
    int limit = 20,
    DateTime? startAfterCreatedAt,
  });

  Future<Result<void>> markAsRead(String uid, String notificationId);

  /// Escreve a mesma notificação na caixa de entrada de cada uid — sem Cloud
  /// Functions, quem detecta o evento (o client que acabou de causá-lo) é
  /// quem espalha a notificação pros outros membros do household.
  Future<Result<void>> notifyUsers(
    List<String> uids, {
    required String householdId,
    required NotificationType type,
    required String title,
    required String body,
  });
}
