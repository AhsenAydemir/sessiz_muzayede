import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router/route_paths.dart';
import '../providers/notification_provider.dart';

/// AppBar'daki bildirim zili; okunmamış sayısı rozette.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<NotificationProvider>().unreadCount;
    return IconButton(
      tooltip: count == 0 ? 'Bildirimler' : '$count okunmamış bildirim',
      onPressed: () => context.push(RoutePaths.notifications),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 9 ? '9+' : '$count'),
        child: Icon(count > 0 ? Icons.notifications : Icons.notifications_none),
      ),
    );
  }
}
