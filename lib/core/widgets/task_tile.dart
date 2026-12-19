import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../utils/date_format.dart';
import 'app_card.dart';
import 'priority_chip.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    this.onTap,
    this.onToggle,
  });

  final TaskItem task;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          InkResponse(
            onTap: onToggle,
            radius: 24,
            child: Icon(
              task.done ? Icons.check_circle : Icons.radio_button_unchecked,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration:
                        task.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${task.subject} - ${formatDue(task.due)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PriorityChip(priority: task.priority),
        ],
      ),
    );
  }
}
