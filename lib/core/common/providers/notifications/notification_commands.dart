import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../di/injection_container.dart';
import '../../../../domain/usecases/schedule_notifications_usecase.dart';
import '../../../../features/quran/presentation/providers/schedule_quran_reading_notification.dart';
import '../../../../features/settings/presentation/providers/schedule_adkar_notification.dart';
import 'notification_access_provider.dart';

class NotificationChanges {
  const NotificationChanges({this.busy = const {}, this.failed = false});
  final Set<String> busy;
  final bool failed;
}

class NotificationCommands extends Notifier<NotificationChanges> {
  @override
  NotificationChanges build() => const NotificationChanges();
  Future<bool> run(String key, Future<void> Function() action) async {
    if (state.busy.contains(key)) return false;
    state = NotificationChanges(
      busy: {...state.busy, key},
      failed: state.failed,
    );
    var failed = false;
    try {
      await action();
      return true;
    } catch (_) {
      failed = true;
      return false;
    } finally {
      state = NotificationChanges(
        busy: {...state.busy}..remove(key),
        failed: failed,
      );
      ref.invalidate(notificationAccessProvider);
    }
  }

  Future<void> sync() async {
    final prefs = sl<SharedPreferences>();
    await Future.wait<void>([
      sl<ScheduleNotificationsUseCase>()(force: true),
      ScheduleAdkarNotification.updateMorningSchedule(
        isEnabled: prefs.getBool('morning_adkar_key') ?? false,
        timeString: prefs.getString('morning_adkar_time_key'),
      ),
      ScheduleAdkarNotification.updateEveningSchedule(
        isEnabled: prefs.getBool('evening_adkar_key') ?? false,
        timeString: prefs.getString('evening_adkar_time_key'),
      ),
      ScheduleQuranReadingNotification.updateSchedule(
        isEnabled: prefs.getBool('is_daily_reminder_enabled_key') ?? false,
        timeString: prefs.getString('daily_reminder_time_key'),
      ),
    ]);
  }
}

final notificationCommandsProvider =
    NotifierProvider<NotificationCommands, NotificationChanges>(
      NotificationCommands.new,
    );
