import 'package:flutter/material.dart';

/// Simple model for a scheme update or application reminder notification.
class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timeLabel,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String type; // 'Reminder' | 'Update'
  final String timeLabel;
  bool isRead;
}

/// Notifications & reminders screen showing sample saved-scheme updates
/// and application reminders with manage and clear controls.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.notifications,
    required this.onMarkRead,
    required this.onMarkAllRead,
    required this.onDismiss,
    required this.onClearAll,
  });

  final List<AppNotification> notifications;
  final ValueChanged<String> onMarkRead;
  final VoidCallback onMarkAllRead;
  final ValueChanged<String> onDismiss;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications & Reminders'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: onMarkAllRead,
              child: const Text('Mark read'),
            ),
          if (notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Clear all reminders',
              onPressed: onClearAll,
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 48,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text('All Caught Up', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text(
                          'You have cleared all notifications and application reminders.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Text(
                      '$unreadCount unread • ${notifications.length} total',
                      style: theme.textTheme.bodySmall,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Sample Notifications',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...notifications.map((n) {
                  final isReminder = n.type == 'Reminder';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    color: n.isRead
                        ? colorScheme.surface
                        : colorScheme.primaryContainer.withOpacity(0.45),
                    child: ListTile(
                      onTap: () => onMarkRead(n.id),
                      leading: CircleAvatar(
                        backgroundColor: colorScheme.primaryContainer,
                        child: Icon(
                          isReminder
                              ? Icons.alarm_rounded
                              : Icons.campaign_outlined,
                          color: colorScheme.primary,
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              n.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w800,
                              ),
                            ),
                          ),
                          if (!n.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(n.message, style: theme.textTheme.bodySmall),
                          const SizedBox(height: 4),
                          Text(
                            '${n.type} • ${n.timeLabel}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        tooltip: 'Dismiss',
                        onPressed: () => onDismiss(n.id),
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
