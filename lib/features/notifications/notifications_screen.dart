import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/services/notification_service.dart';
import '../../core/state/task_controller.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = NotificationService.instance;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final theme = Theme.of(context);
        final items = service.items;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (items.isNotEmpty)
                TextButton(
                  onPressed: service.markAllRead,
                  child: const Text('Mark all read'),
                ),
              if (items.isNotEmpty)
                IconButton(
                  tooltip: 'Clear all',
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: service.clear,
                ),
            ],
          ),
          body: items.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_none,
                  title: 'No notifications',
                  message:
                      'Reminders for tasks that are due soon or overdue appear here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: items.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final notice = items[index];
                    final color = notice.kind == NoticeKind.overdue
                        ? theme.colorScheme.error
                        : (notice.kind == NoticeKind.soon
                            ? Colors.orange
                            : theme.colorScheme.primary);
                    final icon = notice.kind == NoticeKind.overdue
                        ? Icons.error_outline
                        : (notice.kind == NoticeKind.soon
                            ? Icons.schedule
                            : Icons.notifications_active_outlined);
                    return AppCard(
                      onTap: () {
                        service.markRead(notice.id);
                        if (TaskController.instance.byId(notice.taskId) != null) {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.taskDetail,
                            arguments: notice.taskId,
                          );
                        }
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(icon, color: color),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notice.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: notice.read
                                        ? FontWeight.w500
                                        : FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(notice.message),
                                const SizedBox(height: 4),
                                Text(
                                  formatDue(notice.time),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (!notice.read)
                            Container(
                              width: 10,
                              height: 10,
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
