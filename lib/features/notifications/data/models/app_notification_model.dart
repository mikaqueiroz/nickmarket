import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/app_notification.dart';

const _typeNames = {
  NotificationType.priceMin: 'price_min',
  NotificationType.priceSpike: 'price_spike',
  NotificationType.listUpdated: 'list_updated',
  NotificationType.memberJoined: 'member_joined',
  NotificationType.sessionCompleted: 'session_completed',
};

String notificationTypeToString(NotificationType type) => _typeNames[type]!;

NotificationType _typeFromString(String value) {
  return _typeNames.entries.firstWhere((e) => e.value == value, orElse: () => _typeNames.entries.first).key;
}

class AppNotificationModel {
  const AppNotificationModel({
    required this.id,
    required this.householdId,
    required this.type,
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
  });

  final String id;
  final String householdId;
  final NotificationType type;
  final String title;
  final String body;
  final bool read;
  final DateTime createdAt;

  factory AppNotificationModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final createdAt = data['createdAt'];
    return AppNotificationModel(
      id: doc.id,
      householdId: data['householdId'] as String,
      type: _typeFromString(data['type'] as String),
      title: data['title'] as String,
      body: data['body'] as String,
      read: data['read'] as bool? ?? false,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
    );
  }

  AppNotification toEntity() => AppNotification(
    id: id,
    householdId: householdId,
    type: type,
    title: title,
    body: body,
    read: read,
    createdAt: createdAt,
  );
}
