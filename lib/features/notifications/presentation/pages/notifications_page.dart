import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_notification.dart';
import '../providers/notification_providers.dart';

const _pageSize = 20;

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  final List<AppNotification> _notifications = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadFirstPage();
  }

  Future<void> _loadFirstPage() async {
    final page = await ref
        .read(notificationRepositoryProvider)
        .fetchNotificationsPage(widget.uid, limit: _pageSize);
    if (!mounted) return;
    setState(() {
      _notifications.addAll(page);
      _isLoading = false;
      _hasMore = page.length == _pageSize;
    });
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);
    final page = await ref
        .read(notificationRepositoryProvider)
        .fetchNotificationsPage(
          widget.uid,
          limit: _pageSize,
          startAfterCreatedAt: _notifications.last.createdAt,
        );
    if (!mounted) return;
    setState(() {
      _notifications.addAll(page);
      _isLoadingMore = false;
      _hasMore = page.length == _pageSize;
    });
  }

  Future<void> _markAsRead(AppNotification n) async {
    if (n.read) return;
    await ref.read(notificationRepositoryProvider).markAsRead(widget.uid, n.id);
    if (!mounted) return;
    final index = _notifications.indexWhere((x) => x.id == n.id);
    if (index != -1) {
      setState(() {
        _notifications[index] = AppNotification(
          id: n.id,
          householdId: n.householdId,
          type: n.type,
          title: n.title,
          body: n.body,
          read: true,
          createdAt: n.createdAt,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notificações')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
          ? Center(child: Text('Nenhuma notificação ainda.', style: Theme.of(context).textTheme.bodyMedium))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _notifications.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: _isLoadingMore
                          ? const CircularProgressIndicator()
                          : TextButton(onPressed: _loadMore, child: const Text('Carregar mais')),
                    ),
                  );
                }
                final n = _notifications[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: n.read ? null : Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: ListTile(
                    leading: Text(n.emoji, style: const TextStyle(fontSize: 18)),
                    title: Text(n.title),
                    subtitle: Text(n.body),
                    onTap: () => _markAsRead(n),
                  ),
                );
              },
            ),
    );
  }
}
