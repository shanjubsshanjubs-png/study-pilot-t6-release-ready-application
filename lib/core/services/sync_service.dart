import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/task_item.dart';
import 'api_service.dart';
import 'local_store.dart';

/// One change made on the device that still has to reach the server.
class SyncOp {
  const SyncOp({
    required this.id,
    required this.action,
    required this.taskId,
    required this.title,
    required this.at,
  });

  final String id;
  final String action; // create, update or delete
  final String taskId;
  final String title;
  final DateTime at;

  Map<String, dynamic> toJson() => {
        'id': id,
        'action': action,
        'taskId': taskId,
        'title': title,
        'at': at.toIso8601String(),
      };

  factory SyncOp.fromJson(Map<String, dynamic> json) {
    return SyncOp(
      id: json['id'] as String,
      action: json['action'] as String,
      taskId: json['taskId'] as String,
      title: json['title'] as String,
      at: DateTime.parse(json['at'] as String),
    );
  }
}

/// Offline-first sync: every change is saved on the device first, queued, and
/// pushed to the server in the background whenever a connection is available.
class SyncService extends ChangeNotifier {
  SyncService._();

  static final SyncService instance = SyncService._();

  static const Duration interval = Duration(seconds: 20);

  final List<SyncOp> _queue = [];
  bool _syncing = false;
  bool _offline = false;
  DateTime? _lastSynced;
  Timer? _timer;
  int _counter = 0;

  int get pendingCount => _queue.length;
  bool get isSyncing => _syncing;
  bool get isOffline => _offline;
  bool get simulateOffline => ApiService.instance.forceOffline;
  DateTime? get lastSynced => _lastSynced;

  void loadFromStorage() {
    final stored = LocalStore.instance.readList(LocalStore.syncQueueKey);
    if (stored != null) {
      try {
        _queue
          ..clear()
          ..addAll(stored.map(SyncOp.fromJson));
      } catch (_) {
        _queue.clear();
      }
    }
    final last = LocalStore.instance.readString(LocalStore.lastSyncedKey);
    if (last != null) _lastSynced = DateTime.tryParse(last);
  }

  /// Starts the background sync: one attempt now, then every [interval].
  void start() {
    sync();
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => sync());
  }

  void enqueue(String action, TaskItem task) {
    _queue.add(SyncOp(
      id: '${DateTime.now().microsecondsSinceEpoch}-${_counter++}',
      action: action,
      taskId: task.id,
      title: task.title,
      at: DateTime.now(),
    ));
    _persistQueue();
    notifyListeners();
    sync();
  }

  void setSimulateOffline(bool value) {
    ApiService.instance.forceOffline = value;
    _offline = value;
    notifyListeners();
    if (!value) sync();
  }

  Future<void> sync() async {
    if (_syncing) return;

    if (_queue.isEmpty) {
      if (_offline && !simulateOffline) {
        try {
          await ApiService.instance.ping();
          _offline = false;
          notifyListeners();
        } on ApiException {
          _offline = true;
        }
      }
      return;
    }

    _syncing = true;
    notifyListeners();
    try {
      while (_queue.isNotEmpty) {
        await ApiService.instance.pushChange(_queue.first.toJson());
        _queue.removeAt(0);
        _lastSynced = DateTime.now();
        _offline = false;
        _persistQueue();
      }
    } on ApiException {
      _offline = true;
    } finally {
      _syncing = false;
      _persistQueue();
      final last = _lastSynced;
      if (last != null) {
        LocalStore.instance
            .writeString(LocalStore.lastSyncedKey, last.toIso8601String());
      }
      notifyListeners();
    }
  }

  void _persistQueue() {
    LocalStore.instance.writeList(
      LocalStore.syncQueueKey,
      _queue.map((op) => op.toJson()).toList(),
    );
  }
}
