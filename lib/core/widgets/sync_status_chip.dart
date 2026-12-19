import 'package:flutter/material.dart';

import '../services/sync_service.dart';
import '../utils/date_format.dart';

/// Small pill showing whether changes are synced, waiting or offline.
class SyncStatusChip extends StatelessWidget {
  const SyncStatusChip({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: SyncService.instance,
      builder: (context, _) {
        final sync = SyncService.instance;
        final pending = sync.pendingCount;
        final last = sync.lastSynced;

        IconData icon;
        String label;
        Color color;
        if (sync.isSyncing) {
          icon = Icons.sync;
          label = 'Syncing...';
          color = theme.colorScheme.primary;
        } else if (sync.isOffline) {
          icon = Icons.cloud_off;
          label = pending == 0
              ? 'Offline - working from saved data'
              : 'Offline - $pending change(s) saved on this device';
          color = Colors.orange;
        } else if (pending > 0) {
          icon = Icons.cloud_upload_outlined;
          label = '$pending change(s) waiting to sync';
          color = Colors.orange;
        } else {
          icon = Icons.cloud_done;
          label = last == null
              ? 'Saved on this device'
              : 'All changes synced at ${formatTime(last)}';
          color = Colors.green;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
