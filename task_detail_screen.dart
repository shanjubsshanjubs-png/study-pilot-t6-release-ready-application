import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/models/task_item.dart';
import '../../core/state/task_controller.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/priority_chip.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  Future<void> _confirmDelete(BuildContext context, TaskItem task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('"${task.title}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      Navigator.pop(context);
      TaskController.instance.remove(task.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = TaskController.instance;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final task = controller.byId(taskId);
        if (task == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Task details')),
            body: const EmptyState(
              icon: Icons.delete_outline,
              title: 'Task deleted',
              message: 'This task no longer exists.',
            ),
          );
        }

        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Task details'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.taskForm,
                  arguments: task,
                ),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, task),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                task.title,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  PriorityChip(priority: task.priority),
                  const SizedBox(width: AppSpacing.sm),
                  Text(task.subject, style: theme.textTheme.bodyMedium),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.schedule, size: 18),
                        const SizedBox(width: 8),
                        Text('Due: ${formatDue(task.due)}'),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      task.notes.isEmpty ? 'No notes added.' : task.notes,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: task.done ? 'Mark as pending' : 'Mark as done',
                icon: task.done ? Icons.undo : Icons.check,
                onPressed: () => controller.toggleDone(task.id),
              ),
            ],
          ),
        );
      },
    );
  }
}
