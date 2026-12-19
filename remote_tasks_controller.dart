import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/remote_task.dart';
import '../services/api_service.dart';
import '../services/local_store.dart';

enum LoadStatus { idle, loading, success, error }

/// Holds the tasks loaded from the server, the loading/error state and the
/// auto-refresh timer. The last result is cached so the list also works offline.
class RemoteTasksController extends ChangeNotifier {
  RemoteTasksController._();

  static final RemoteTasksController instance = RemoteTasksController._();

  static const Duration refreshInterval = Duration(seconds: 30);

  LoadStatus _status = LoadStatus.idle;
  List<RemoteTask> _items = const [];
  String? _error;
  DateTime? _lastUpdated;
  bool _busy = false;
  bool _autoRefresh = true;
  Timer? _timer;

  LoadStatus get status => _status;
  List<RemoteTask> get items => _items;
  String? get error => _error;
  DateTime? get lastUpdated => _lastUpdated;
  bool get hasData => _items.isNotEmpty;
  bool get autoRefresh => _autoRefresh;

  /// Restores the list saved by the last successful load.
  void loadCache() {
    final stored = LocalStore.instance.readList(LocalStore.remoteCacheKey);
    if (stored != null) {
      try {
        _items = stored.map(RemoteTask.fromJson).toList();
      } catch (_) {
        _items = const [];
      }
    }
    final updated = LocalStore.instance.readString(LocalStore.remoteUpdatedKey);
    if (updated != null) _lastUpdated = DateTime.tryParse(updated);
  }

  /// Loads tasks. With [silent] the existing list stays visible (used for
  /// pull-to-refresh and the automatic refresh).
  Future<void> load({bool silent = false}) async {
    if (_busy) return;
    _busy = true;
    if (!silent || _items.isEmpty) {
      _status = LoadStatus.loading;
      _error = null;
      notifyListeners();
    }
    try {
      _items = await ApiService.instance.fetchTasks();
      _status = LoadStatus.success;
      _error = null;
      _lastUpdated = DateTime.now();
      LocalStore.instance.writeList(
        LocalStore.remoteCacheKey,
        _items.map((item) => item.toJson()).toList(),
      );
      LocalStore.instance.writeString(
        LocalStore.remoteUpdatedKey,
        _lastUpdated!.toIso8601String(),
      );
    } on ApiException catch (e) {
      _error = e.message;
      _status = _items.isEmpty ? LoadStatus.error : LoadStatus.success;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void startAutoRefresh() {
    _timer?.cancel();
    if (!_autoRefresh) return;
    _timer = Timer.periodic(refreshInterval, (_) => load(silent: true));
  }

  void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
  }

  void setAutoRefresh(bool value) {
    _autoRefresh = value;
    if (value) {
      startAutoRefresh();
    } else {
      stopAutoRefresh();
    }
    notifyListeners();
  }
}
