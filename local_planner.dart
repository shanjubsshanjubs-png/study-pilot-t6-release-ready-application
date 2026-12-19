import '../models/task_item.dart';
import '../utils/date_format.dart';

/// Built-in study planner. It reads the student's tasks and answers common
/// questions with simple rules, so the assistant also works without internet
/// or an API key.
class LocalPlanner {
  LocalPlanner._();

  static String answer(String question, List<TaskItem> tasks, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final q = question.toLowerCase();
    final pending = tasks.where((t) => !t.done).toList()
      ..sort((a, b) => a.due.compareTo(b.due));

    if (_has(q, ['overdue', 'late', 'missed'])) {
      return _overdue(pending, current);
    }
    if (_has(q, ['progress', 'completed', 'how am i'])) {
      return _progress(tasks);
    }
    if (_has(q, ['urgent', 'priority', 'important', 'first', 'most'])) {
      return _priorities(pending);
    }
    if (_has(q, ['plan', 'schedule', 'today', 'tomorrow', 'week'])) {
      return _plan(pending, current);
    }
    if (_has(q, ['tip', 'focus', 'study', 'concentrate', 'pomodoro'])) {
      return _tips();
    }
    return _help();
  }

  static bool _has(String text, List<String> words) =>
      words.any((word) => text.contains(word));

  static String _label(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  static String _overdue(List<TaskItem> pending, DateTime now) {
    final overdue = pending.where((t) => t.due.isBefore(now)).toList();
    if (overdue.isEmpty) return 'Good news - you have no overdue tasks.';
    final buffer = StringBuffer('These tasks are overdue:\n');
    for (final task in overdue) {
      buffer.writeln('- ${task.title} (was due ${formatDue(task.due)})');
    }
    buffer.write('Try to finish the oldest one first.');
    return buffer.toString();
  }

  static String _progress(List<TaskItem> tasks) {
    if (tasks.isEmpty) {
      return 'You have no tasks yet. Add one from the Tasks tab to start tracking progress.';
    }
    final done = tasks.where((t) => t.done).length;
    final percent = (done / tasks.length * 100).round();
    final left = tasks.length - done;
    return 'You have completed $done of ${tasks.length} tasks ($percent%). $left left to go.';
  }

  static String _priorities(List<TaskItem> pending) {
    if (pending.isEmpty) {
      return 'You have no pending tasks, so nothing is urgent right now.';
    }
    final ranked = [...pending]..sort((a, b) {
        final byPriority = b.priority.index.compareTo(a.priority.index);
        return byPriority != 0 ? byPriority : a.due.compareTo(b.due);
      });
    final top = ranked.take(3).toList();
    final buffer = StringBuffer('Start with these:\n');
    for (var i = 0; i < top.length; i++) {
      final task = top[i];
      buffer.writeln(
          '${i + 1}. ${task.title} (${_label(task.priority)} priority, due ${formatDue(task.due)})');
    }
    return buffer.toString().trim();
  }

  static String _plan(List<TaskItem> pending, DateTime now) {
    if (pending.isEmpty) {
      return 'You are all caught up. Enjoy the free time or add a new task.';
    }
    final today = DateTime(now.year, now.month, now.day);
    final soon = pending.where((t) {
      final day = DateTime(t.due.year, t.due.month, t.due.day);
      return day.difference(today).inDays <= 1;
    }).toList();
    if (soon.isEmpty) {
      final next = pending.first;
      return 'Nothing is due today or tomorrow. Your next task is "${next.title}" (${formatDue(next.due)}). Starting it early is a good use of free time.';
    }
    final buffer = StringBuffer('Here is a simple plan:\n');
    var start = DateTime(now.year, now.month, now.day, now.hour + 1);
    for (final task in soon.take(4)) {
      final end = start.add(const Duration(minutes: 45));
      buffer.writeln('${formatTime(start)} - ${formatTime(end)}: ${task.title}');
      start = end.add(const Duration(minutes: 10));
    }
    buffer.write('Take a short break between blocks.');
    return buffer.toString();
  }

  static String _tips() {
    return 'Study tips:\n'
        '1. Use 25-minute focus blocks with 5-minute breaks.\n'
        '2. Start with the hardest task while you are fresh.\n'
        '3. Keep your phone away and study one subject per block.';
  }

  static String _help() {
    return 'I can help you plan your day, find what is urgent or overdue, and show your progress. '
        'Try asking: "Plan my day", "What is most urgent?" or "Show my progress".';
  }
}
