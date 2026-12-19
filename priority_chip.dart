import 'package:flutter/material.dart';

import '../models/task_item.dart';

class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color color;
    switch (priority) {
      case TaskPriority.high:
        label = 'High';
        color = Colors.red;
        break;
      case TaskPriority.medium:
        label = 'Medium';
        color = Colors.orange;
        break;
      case TaskPriority.low:
        label = 'Low';
        color = Colors.green;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
