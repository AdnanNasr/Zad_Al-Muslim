import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/usecases/schedule_notifications_usecase.dart';
import '../../core/utils/notifications/notification_inbox_service.dart';
import '../../core/di/injection_container.dart';
import '../../core/utils/log/app_logger.dart';

class AppLifecycleObserver extends WidgetsBindingObserver {
  final ScheduleNotificationsUseCase scheduleNotificationsUseCase;
  final SharedPreferences sharedPreferences;
  final Future<String> Function() _readTimezone;
  final Future<void> Function() _reconcileInbox;
  Future<void>? _resumeTask;

  AppLifecycleObserver({
    required this.scheduleNotificationsUseCase,
    required this.sharedPreferences,
    Future<String> Function()? readTimezone,
    Future<void> Function()? reconcileInbox,
  }) : _readTimezone =
           readTimezone ??
           (() async => (await FlutterTimezone.getLocalTimezone()).identifier),
       _reconcileInbox =
           reconcileInbox ?? (() => sl<NotificationInboxService>().reconcile());

  static const String _lastTimezoneKey = 'last_known_timezone';

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(handleResume());
    }
  }

  /// Repeated resume events share one operation, preventing duplicate schedules.
  Future<void> handleResume() {
    return _resumeTask ??= _handleResume().whenComplete(
      () => _resumeTask = null,
    );
  }

  Future<void> _handleResume() async {
    await Future.wait([_reconcile(), _checkAndSchedule()]);
  }

  Future<void> _reconcile() async {
    try {
      await _reconcileInbox();
    } catch (error, stackTrace) {
      AppLogger.logger.e(
        'تعذر تحديث صندوق الإشعارات: $error',
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _checkAndSchedule() async {
    try {
      final currentTimezone = await _readTimezone();
      final lastTimezone = sharedPreferences.getString(_lastTimezoneKey);

      bool timezoneChanged = lastTimezone != currentTimezone;

      // Call the use case. It internally checks for the 20-hour window
      // but we force it if the timezone has changed.
      await scheduleNotificationsUseCase(force: timezoneChanged);

      if (timezoneChanged) {
        await sharedPreferences.setString(_lastTimezoneKey, currentTimezone);
      }
    } catch (error, stackTrace) {
      AppLogger.logger.e(
        'تعذر جدولة الإشعارات عند الاستئناف: $error',
        stackTrace: stackTrace,
      );
    }
  }
}
