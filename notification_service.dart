import 'dart:async';

import 'package:flutter/foundation.dart';

import '../state/task_controller.dart';
import '../utils/date_format.dart';
import 'local_store.dart';

enum NoticeKind { soon, overdue, info }

class AppNotification {
  AppNotification({
    required this.id,
    required this.taskId,
    required this.kind,
    required this.title,
    required this.message,
    required this.time,
    this.read = false,
  });

  final String id;
  final String taskId;
  final NoticeKind kind;
  final String title;
  final String message;
  final DateTime time;
  bool read;

  Map<String, dynamic> toJson() => {
        'id': id,
        'taskId': taskId,
        'kind': kind.name,
        'title': title,
        'message': message,
        'time': time.toIso8601String(),
        'read': read,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      taskId: json['taskId'] as String,
      kind: NoticeKind.values.firstWhere(
        (k) => k.name == json['kind'],
        orElse: () => NoticeKind.info,
      ),
      title: json['title'] as String,
      message: json['message'] as String,
      time: DateTime.parse(json['time'] as String),
      read: json['read'] as bool? ?? false,
    );
  }
}

/// In-app reminders: checks the task list regularly and raises a notification
/// when a task is due soon or overdue. The app shows it as an alert banner and
/// keeps it in the notification list.
class NotificationService extends ChangeNotifier {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const List<int> leadOptions = [15, 30, 60];

  final List<AppNotification> _items = [];
  AppNotification? _alert;
  bool _enabled = true;
  int _leadMinutes = 30;
  Timer? _timer;

  bool get enabled => _enabled;
  int get leadMinutes => _leadMinutes;
  List<AppNotification> get items => List.unmodifiable(_items.reversed);
  int get unreadCount => _items.where((n) => !n.read).length;

  void loadFromStorage() {
    final enabled = LocalStore.instance.readBool(LocalStore.remindersEnabledKey);
    if (enabled != null) _enabled = enabled;
    final lead = LocalStore.instance.readInt(LocalStore.leadMinutesKey);
    if (lead != null && leadOptions.contains(lead)) _leadMinutes = lead;
    final stored = LocalStore.instance.readList(LocalStore.notificationsKey);
    if (stored != null) {
      try {
        _items
          ..clear()
          ..addAll(stored.map(AppNotification.fromJson));
      } catch (_) {
        _items.clear();
      }
    }
  }

  void start() {
    TaskController.instance.addListener(check);
    check();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => check());
  }

  /// The newest notification that has not been shown as a banner yet.
  AppNotification? takeAlert() {
    final alert = _alert;
    _alert = null;
    return alert;
  }

  void setEnabled(bool value) {
    _enabled = value;
    LocalStore.instance.writeBool(LocalStore.remindersEnabledKey, value);
    notifyListeners();
    if (value) check();
  }

  void setLeadMinutes(int value) {
    if (!leadOptions.contains(value)) return;
    _leadMinutes = value;
    LocalStore.instance.writeInt(LocalStore.leadMinutesKey, value);
    notifyListeners();
    check();
  }

  void check({DateTime? now}) {
    if (!_enabled) return;
    final current = now ?? DateTime.now();
    var changed = false;
    for (final task in TaskController.instance.all) {
      if (task.done) continue;
      final minutes = task.due.difference(current).inMinutes;
      if (task.due.isBefore(current)) {
        changed = _add(
              task.id,
              NoticeKind.overdue,
              'Overdue',
              '"${task.title}" was due ${formatDue(task.due)}.',
              current,
            ) ||
            changed;
      } else if (minutes <= _leadMinutes) {
        changed = _add(
              task.id,
              NoticeKind.soon,
              'Due soon',
              minutes <= 0
                  ? '"${task.title}" is due now.'
                  : '"${task.title}" is due in $minutes min.',
              current,
            ) ||
            changed;
      }
    }
    if (changed) {
      _save();
      notifyListeners();
    }
  }

  void sendTest() {
    final now = DateTime.now();
    final notice = AppNotification(
      id: 'test:${now.microsecondsSinceEpoch}',
      taskId: '',
      kind: NoticeKind.info,
      title: 'Test reminder',
      message: 'Reminders are working. Alerts like this appear before tasks are due.',
      time: now,
    );
    _items.add(notice);
    _alert = notice;
    _save();
    notifyListeners();
  }

  void markRead(String id) {
    for (final item in _items) {
      if (item.id == id) item.read = true;
    }
    _save();
    notifyListeners();
  }

  void markAllRead() {
    for (final item in _items) {
      item.read = true;
    }
    _save();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _save();
    notifyListeners();
  }

  bool _add(String taskId, NoticeKind kind, String title, String message,
      DateTime time) {
    final id = '${kind.name}:$taskId';
    if (_items.any((n) => n.id == id)) return false;
    final notice = AppNotification(
      id: id,
      taskId: taskId,
      kind: kind,
      title: title,
      message: message,
      time: time,
    );
    _items.add(notice);
    _alert = notice;
    return true;
  }

  void _save() {
    LocalStore.instance.writeList(
      LocalStore.notificationsKey,
      _items.map((n) => n.toJson()).toList(),
    );
  }
}
