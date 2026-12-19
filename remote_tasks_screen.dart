import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/models/remote_task.dart';
import '../../core/models/task_item.dart';
import '../../core/services/api_service.dart';
import '../../core/state/remote_tasks_controller.dart';
import '../../core/state/task_controller.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/primary_button.dart';

/// Tasks fetched from a REST API, with loading, error and auto-refresh states.
class RemoteTasksScreen extends StatefulWidget {
  const RemoteTasksScreen({super.key});

  @override
  State<RemoteTasksScreen> createState() => _RemoteTasksScreenState();
}

class _RemoteTasksScreenState extends State<RemoteTasksScreen> {
  final RemoteTasksController _remote = RemoteTasksController.instance;
  final Set<int> _imported = {};
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _remote.load(silent: _remote.hasData);
      _remote.startAutoRefresh();
    });
  }

  @override
  void dispose() {
    _remote.stopAutoRefresh();
    super.dispose();
  }

  String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _import(RemoteTask item) {
    TaskController.instance.add(
      title: _capitalize(item.title),
      subject: 'Other',
      due: DateTime.now().add(const Duration(days: 1)),
      priority: TaskPriority.medium,
      notes: 'Imported from the server',
    );
    setState(() => _imported.add(item.id));
    _snack('Added to your tasks');
  }

  Future<void> _upload() async {
    final pending =
        TaskController.instance.all.where((task) => !task.done).toList();
    if (pending.isEmpty) {
      _snack('No pending tasks to upload');
      return;
    }
    setState(() => _uploading = true);
    var uploaded = 0;
    String? error;
    for (final task in pending) {
      try {
        await ApiService.instance
            .createTask(title: task.title, completed: task.done);
        uploaded++;
      } on ApiException catch (e) {
        error = e.message;
        break;
      }
    }
    if (!mounted) return;
    setState(() => _uploading = false);
    _snack(error == null
        ? 'Uploaded $uploaded of ${pending.length} tasks'
        : 'Uploaded $uploaded of ${pending.length}. $error');
  }

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);

    if (_remote.status == LoadStatus.loading && !_remote.hasData) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading tasks from the server...'),
          ],
        ),
      );
    }

    if (_remote.status == LoadStatus.error && !_remote.hasData) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 64, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text(
                _remote.error ?? 'Something went wrong.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 220,
                child: PrimaryButton(
                  label: 'Try again',
                  icon: Icons.refresh,
                  onPressed: () => _remote.load(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final updated = _remote.lastUpdated;
    final items = _remote.items;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
          child: Row(
            children: [
              Icon(
                _remote.autoRefresh ? Icons.circle : Icons.circle_outlined,
                size: 10,
                color: Colors.green,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  updated == null
                      ? ''
                      : 'Updated ${formatTime(updated)}'
                          '${_remote.autoRefresh ? ' - refreshing every 30 s' : ''}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        if (_remote.error != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: AppCard(
              child: Row(
                children: [
                  Icon(Icons.warning_amber, color: theme.colorScheme.error),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text("Couldn't refresh: ${_remote.error}"),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _remote.load(silent: true),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, 0, AppSpacing.md, 96),
              itemCount: items.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final item = items[index];
                final imported = _imported.contains(item.id);
                return AppCard(
                  child: Row(
                    children: [
                      Icon(
                        item.completed
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _capitalize(item.title),
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      TextButton(
                        onPressed: imported ? null : () => _import(item),
                        child: Text(imported ? 'Imported' : 'Import'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Server tasks'),
        actions: [
          ListenableBuilder(
            listenable: _remote,
            builder: (context, _) => IconButton(
              tooltip: _remote.autoRefresh
                  ? 'Auto-refresh on'
                  : 'Auto-refresh off',
              icon: Icon(
                  _remote.autoRefresh ? Icons.sync : Icons.sync_disabled),
              onPressed: () => _remote.setAutoRefresh(!_remote.autoRefresh),
            ),
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => _remote.load(silent: _remote.hasData),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _remote,
        builder: (context, _) => _buildBody(context),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploading ? null : _upload,
        icon: _uploading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.cloud_upload_outlined),
        label: Text(_uploading ? 'Uploading...' : 'Upload my tasks'),
      ),
    );
  }
}
