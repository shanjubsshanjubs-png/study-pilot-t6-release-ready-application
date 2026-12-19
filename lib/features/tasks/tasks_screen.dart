import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/state/task_controller.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/notification_bell.dart';
import '../../core/widgets/sync_status_chip.dart';
import '../../core/widgets/task_tile.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = TaskController.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          const NotificationBell(),
          IconButton(
            tooltip: 'Server tasks',
            icon: const Icon(Icons.cloud_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.remoteTasks),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
            child: TextField(
              onChanged: controller.setQuery,
              decoration: InputDecoration(
                hintText: 'Search tasks',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: SegmentedButton<TaskFilter>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment<TaskFilter>(
                      value: TaskFilter.all, label: Text('All')),
                  ButtonSegment<TaskFilter>(
                      value: TaskFilter.pending, label: Text('Pending')),
                  ButtonSegment<TaskFilter>(
                      value: TaskFilter.done, label: Text('Done')),
                ],
                selected: {controller.filter},
                onSelectionChanged: (selection) =>
                    controller.setFilter(selection.first),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SyncStatusChip(),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final tasks = controller.visible;
                if (tasks.isEmpty) {
                  return EmptyState(
                    icon: Icons.task_alt,
                    title: 'No tasks here',
                    message: controller.total == 0
                        ? 'Tap Add task to create your first one.'
                        : 'Try a different search or filter.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, AppSpacing.sm, AppSpacing.md, 96),
                  itemCount: tasks.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return Dismissible(
                      key: ValueKey(task.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        controller.remove(task.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Deleted "${task.title}"'),
                            action: SnackBarAction(
                              label: 'Undo',
                              onPressed: () => controller.restore(task),
                            ),
                          ),
                        );
                      },
                      child: TaskTile(
                        task: task,
                        onToggle: () => controller.toggleDone(task.id),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.taskDetail,
                          arguments: task.id,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.taskForm),
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),
    );
  }
}
