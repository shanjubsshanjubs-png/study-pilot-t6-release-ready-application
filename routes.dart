import 'package:flutter/material.dart';

import '../core/models/task_item.dart';
import '../features/auth/register_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/tasks/remote_tasks_screen.dart';
import '../features/tasks/task_detail_screen.dart';
import '../features/tasks/task_form_screen.dart';
import 'auth_gate.dart';

/// Central place for every route name in the app.
class AppRoutes {
  AppRoutes._();

  static const String register = '/register';
  static const String taskDetail = '/task-detail';
  static const String taskForm = '/task-form';
  static const String remoteTasks = '/remote-tasks';
  static const String notifications = '/notifications';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case register:
        return MaterialPageRoute<void>(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );
      case taskDetail:
        final id = settings.arguments as String;
        return MaterialPageRoute<void>(
          builder: (_) => TaskDetailScreen(taskId: id),
          settings: settings,
        );
      case taskForm:
        final task = settings.arguments as TaskItem?;
        return MaterialPageRoute<void>(
          builder: (_) => TaskFormScreen(task: task),
          settings: settings,
        );
      case remoteTasks:
        return MaterialPageRoute<void>(
          builder: (_) => const RemoteTasksScreen(),
          settings: settings,
        );
      case notifications:
        return MaterialPageRoute<void>(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const AuthGate(),
          settings: settings,
        );
    }
  }
}
