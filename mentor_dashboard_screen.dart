import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/data/sample_data.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/stat_tile.dart';

class MentorDashboardScreen extends StatelessWidget {
  const MentorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalDone =
        sampleStudents.fold<int>(0, (sum, s) => sum + s.completed);
    final totalTasks = sampleStudents.fold<int>(0, (sum, s) => sum + s.total);
    final average =
        totalTasks == 0 ? 0 : ((totalDone / totalTasks) * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Mentor dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.groups,
                  value: '${sampleStudents.length}',
                  label: 'Students',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatTile(
                  icon: Icons.trending_up,
                  value: '$average%',
                  label: 'Avg. progress',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Student progress'),
          const SizedBox(height: AppSpacing.sm),
          for (final student in sampleStudents) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          student.name,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text('${student.completed}/${student.total} tasks',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: student.progress,
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
