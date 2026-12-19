import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/services/local_store.dart';
import 'core/services/notification_service.dart';
import 'core/services/sync_service.dart';
import 'core/state/remote_tasks_controller.dart';
import 'core/state/task_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Offline-first: restore everything saved on the device before the UI starts.
  await LocalStore.instance.init();
  await TaskController.instance.loadFromStorage();
  SyncService.instance.loadFromStorage();
  NotificationService.instance.loadFromStorage();
  RemoteTasksController.instance.loadCache();

  // Background work while the app is open.
  SyncService.instance.start();
  NotificationService.instance.start();

  runApp(const StudyPilotApp());
}
