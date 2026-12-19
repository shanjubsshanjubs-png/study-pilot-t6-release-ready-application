import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/models/task_item.dart';
import '../../core/state/task_controller.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';

/// Create a new task, or edit one when [task] is given.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.task});

  final TaskItem? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title =
      TextEditingController(text: widget.task?.title ?? '');
  late final TextEditingController _notes =
      TextEditingController(text: widget.task?.notes ?? '');
  late String? _subject = widget.task?.subject;
  late DateTime? _due = widget.task?.due;
  late TaskPriority _priority = widget.task?.priority ?? TaskPriority.medium;

  bool get _isEdit => widget.task != null;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _due ?? now;
    final firstDate = initial.isBefore(today)
        ? DateTime(initial.year, initial.month, initial.day)
        : today;

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime:
          TimeOfDay.fromDateTime(_due ?? now.add(const Duration(hours: 1))),
    );
    if (time == null || !mounted) return;

    setState(() {
      _due = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final controller = TaskController.instance;
    if (_isEdit) {
      controller.update(widget.task!.copyWith(
        title: _title.text.trim(),
        subject: _subject,
        due: _due,
        priority: _priority,
        notes: _notes.text.trim(),
      ));
    } else {
      controller.add(
        title: _title.text.trim(),
        subject: _subject!,
        due: _due!,
        priority: _priority,
        notes: _notes.text.trim(),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit task' : 'New task')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              AppTextField(
                controller: _title,
                label: 'Title',
                icon: Icons.title,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Title is required';
                  if (text.length < 3) {
                    return 'Title must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _subject,
                decoration: InputDecoration(
                  labelText: 'Subject',
                  prefixIcon: const Icon(Icons.book_outlined),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: [
                  for (final subject in kSubjects)
                    DropdownMenuItem<String>(
                      value: subject,
                      child: Text(subject),
                    ),
                ],
                onChanged: (value) => setState(() => _subject = value),
                validator: (value) =>
                    value == null ? 'Choose a subject' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              FormField<DateTime>(
                initialValue: _due,
                validator: (value) =>
                    value == null ? 'Pick a due date and time' : null,
                builder: (state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCard(
                        onTap: () async {
                          await _pickDue();
                          state.didChange(_due);
                        },
                        child: Row(
                          children: [
                            const Icon(Icons.event),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _due == null
                                    ? 'Pick due date and time'
                                    : formatDue(_due!),
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                      if (state.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 12),
                          child: Text(
                            state.errorText ?? '',
                            style: TextStyle(
                              color: theme.colorScheme.error,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Priority', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<TaskPriority>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment<TaskPriority>(
                      value: TaskPriority.low, label: Text('Low')),
                  ButtonSegment<TaskPriority>(
                      value: TaskPriority.medium, label: Text('Medium')),
                  ButtonSegment<TaskPriority>(
                      value: TaskPriority.high, label: Text('High')),
                ],
                selected: {_priority},
                onSelectionChanged: (selection) =>
                    setState(() => _priority = selection.first),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _notes,
                label: 'Notes (optional)',
                icon: Icons.notes,
                maxLines: 3,
                maxLength: 200,
                keyboardType: TextInputType.multiline,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: _isEdit ? 'Save changes' : 'Add task',
                icon: Icons.check,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
