import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../models/app_notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _notifications(String uid) =>
      _firestore.collection('users').doc(uid).collection('notifications');

  @override
  Stream<List<AppNotification>> watchNotifications(String uid) {
    return _notifications(uid).orderBy('createdAt', descending: true).snapshots().map(
      (snap) => snap.docs.map((doc) => AppNotificationModel.fromDoc(doc).toEntity()).toList(),
    );
  }

  @override
  Future<List<AppNotification>> fetchNotificationsPage(
    String uid, {
    int limit = 20,
    DateTime? startAfterCreatedAt,
  }) async {
    var query = _notifications(uid).orderBy('createdAt', descending: true).limit(limit);
    if (startAfterCreatedAt != null) {
      query = query.startAfter([Timestamp.fromDate(startAfterCreatedAt)]);
    }
    final snap = await query.get();
    return snap.docs.map((doc) => AppNotificationModel.fromDoc(doc).toEntity()).toList();
  }

  @override
  Future<Result<void>> markAsRead(String uid, String notificationId) async {
    try {
      await _notifications(uid).doc(notificationId).update({'read': true});
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao marcar notificação como lida.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> notifyUsers(
    List<String> uids, {
    required String householdId,
    required NotificationType type,
    required String title,
    required String body,
  }) async {
    try {
      final batch = _firestore.batch();
      for (final uid in uids) {
        batch.set(_notifications(uid).doc(), {
          'householdId': householdId,
          'type': notificationTypeToString(type),
          'title': title,
          'body': body,
          'read': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(UnknownFailure(e.message ?? 'Falha ao enviar notificação.'));
    } catch (_) {
      return const Result.err(UnknownFailure());
    }
  }
}
