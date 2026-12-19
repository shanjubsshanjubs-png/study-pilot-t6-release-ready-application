import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/state/task_controller.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/notification_bell.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/stat_tile.dart';
import '../../core/widgets/task_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenAssistant,
    required this.onOpenTasks,
  });

  final VoidCallback onOpenAssistant;
  final VoidCallback onOpenTasks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = TaskController.instance;
    final name =
        AuthService.instance.currentUser?.name.split(' ').first ?? 'there';

    return Scaffold(
      appBar: AppBar(
        title: const Text('StudyPilot'),
        actions: const [NotificationBell()],
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final upcoming = controller.upcoming;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                'Welcome back, $name',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text("Here's your day at a glance.",
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      icon: Icons.today,
                      value: '${controller.dueTodayCount}',
                      label: 'Due today',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: StatTile(
                      icon: Icons.pending_actions,
                      value: '${controller.pendingCount}',
                      label: 'Pending',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: StatTile(
                      icon: Icons.task_alt,
                      value: '${controller.completedCount}',
                      label: 'Completed',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(
                title: 'Upcoming tasks',
                actionLabel: 'See all',
                onAction: onOpenTasks,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (upcoming.isEmpty)
                const AppCard(
                  child: Text('All caught up. Add a task from the Tasks tab.'),
                )
              else
                for (final task in upcoming) ...[
                  TaskTile(
                    task: task,
                    onToggle: () => controller.toggleDone(task.id),
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.taskDetail,
                      arguments: task.id,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              const SizedBox(height: AppSpacing.md),
              AppCard(
                onTap: onOpenAssistant,
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    const Expanded(
                      child:
                          Text('Need help planning? Ask the AI assistant.'),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
