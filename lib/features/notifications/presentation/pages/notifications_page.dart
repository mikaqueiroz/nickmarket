import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/notification_providers.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(userNotificationsProvider(uid));

    return Scaffold(
      appBar: AppBar(title: const Text('Notificações')),
      body: notificationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro ao carregar notificações: $error')),
        data: (notifications) {
          if (notifications.isEmpty) {
            return Center(
              child: Text('Nenhuma notificação ainda.', style: Theme.of(context).textTheme.bodyMedium),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final n = notifications[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                color: n.read ? null : Theme.of(context).colorScheme.surfaceContainerHighest,
                child: ListTile(
                  leading: Text(n.emoji, style: const TextStyle(fontSize: 18)),
                  title: Text(n.title),
                  subtitle: Text(n.body),
                  onTap: () {
                    if (!n.read) ref.read(notificationRepositoryProvider).markAsRead(uid, n.id);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
