import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../utils/notifications/notification_service.dart';

class NotificationAccess {
  const NotificationAccess({
    required this.allowed,
    required this.exactAlarms,
    required this.pendingCount,
  });
  final bool? allowed;
  // null means not required or not supported on this platform.
  final bool? exactAlarms;
  final int pendingCount;
  bool get blocked => allowed == false || exactAlarms == false;
}

class NotificationAccessService {
  FlutterLocalNotificationsPlugin get plugin => NotificationService.plugin;
  Future<NotificationAccess> read() async {
    bool? allowed;
    bool? exact;
    if (Platform.isAndroid) {
      final android = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      allowed = await android?.areNotificationsEnabled();
      exact = await android?.canScheduleExactNotifications();
    } else if (Platform.isIOS) {
      final permission = await plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.checkPermissions();
      allowed = permission?.isEnabled;
    }
    final pending = await plugin.pendingNotificationRequests();
    return NotificationAccess(
      allowed: allowed,
      exactAlarms: exact,
      pendingCount: pending.length,
    );
  }

  Future<void> request() async {
    if (Platform.isAndroid) {
      await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } else if (Platform.isIOS) {
      await plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  Future<void> requestExactAlarms() async {
    if (Platform.isAndroid) {
      await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestExactAlarmsPermission();
    }
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }
}

final notificationAccessServiceProvider = Provider(
  (ref) => NotificationAccessService(),
);
final notificationAccessProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(notificationAccessServiceProvider).read(),
);
