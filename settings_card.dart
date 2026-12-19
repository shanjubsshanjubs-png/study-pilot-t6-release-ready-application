import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/sync_service.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sync_status_chip.dart';

/// Offline, sync and reminder settings shown on the Profile screen.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = SyncService.instance;
    final notices = NotificationService.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([sync, notices]),
      builder: (context, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'Sync and reminders'),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SyncStatusChip(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Work offline (demo)'),
                    subtitle: const Text(
                        'Changes are saved on this device and sync later.'),
                    value: sync.simulateOffline,
                    onChanged: sync.setSimulateOffline,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: sync.isSyncing ? null : sync.sync,
                      icon: const Icon(Icons.sync),
                      label: const Text('Sync now'),
                    ),
                  ),
                  const Divider(height: AppSpacing.lg),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Task reminders'),
                    subtitle:
                        const Text('Alert me when a task is due soon or overdue.'),
                    value: notices.enabled,
                    onChanged: notices.setEnabled,
                  ),
                  Row(
                    children: [
                      const Expanded(child: Text('Remind me before due')),
                      DropdownButton<int>(
                        value: notices.leadMinutes,
                        items: [
                          for (final minutes in NotificationService.leadOptions)
                            DropdownMenuItem<int>(
                              value: minutes,
                              child: Text('$minutes min'),
                            ),
                        ],
                        onChanged: notices.enabled
                            ? (value) {
                                if (value != null) notices.setLeadMinutes(value);
                              }
                            : null,
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: notices.sendTest,
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: const Text('Send test reminder'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
