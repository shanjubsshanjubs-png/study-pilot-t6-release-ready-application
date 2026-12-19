import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../services/notification_service.dart';

/// Bell icon with an unread badge that opens the notification list.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: NotificationService.instance,
      builder: (context, _) {
        final count = NotificationService.instance.unreadCount;
        return IconButton(
          tooltip: 'Notifications',
          icon: Badge.count(
            count: count,
            isLabelVisible: count > 0,
            child: const Icon(Icons.notifications_outlined),
          ),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
        );
      },
    );
  }
}
