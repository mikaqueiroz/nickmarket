enum NotificationType { priceMin, priceSpike, listUpdated, memberJoined, sessionCompleted }

class AppNotification {
  const AppNotification({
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

  static const _emojiByType = {
    NotificationType.priceMin: '📉',
    NotificationType.priceSpike: '📈',
    NotificationType.listUpdated: '📝',
    NotificationType.memberJoined: '👥',
    NotificationType.sessionCompleted: '✅',
  };

  String get emoji => _emojiByType[type] ?? '🔔';
}
