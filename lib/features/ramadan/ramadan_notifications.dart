import 'package:hijri/hijri_calendar.dart';
import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../core/common/providers/language_provider.dart';
import '../../core/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../core/di/injection_container.dart';
import '../../core/utils/log/app_logger.dart';
import '../../core/utils/notifications/notification_service.dart';
import 'ramadan_config.dart';
import 'ramadan_model.dart';
import 'ramadan_providers.dart';

bool isRamadanNotification(int id) => id >= 730000 && id < 730014;

class RamadanNotificationScheduler {
  RamadanNotificationScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    SharedPreferences? preferences,
    DateTime Function()? clock,
  }) : _plugin = plugin ?? NotificationService.plugin,
       _preferences = preferences,
       _clock = clock ?? DateTime.now;
  final FlutterLocalNotificationsPlugin _plugin;
  final SharedPreferences? _preferences;
  final DateTime Function() _clock;
  int _revision = 0;
  Future<void> _queue = Future.value();
  Future<void> get settled => _queue;
  Future<void> update(
    bool enabled,
    List<RamadanDay> days, {
    required String title,
    required String suhoor,
    required String reading,
  }) {
    final revision = ++_revision;
    return _queue = _queue
        .catchError((Object e) {
          AppLogger.logger.w('Ramadan schedule: $e');
        })
        .then((_) async {
          final plugin = _plugin;
          for (var id = 730000; id < 730014; id++) {
            await plugin.cancel(id: id);
          }
          if (!enabled || revision != _revision) return;
          final prefs = _preferences ?? sl<SharedPreferences>();
          final now = _clock();
          if (HijriCalendar.fromDate(now).hMonth != 9) return;
          for (var i = 0; i < 7; i++) {
            final day = i < days.length ? days[i] : null;
            if (day == null) break;
            if (HijriCalendar.fromDate(day.date).hMonth != 9) continue;
            final times = <DateTime?>[
              prefs.getBool('ramadan_suhoor') == true
                  ? day.fajr?.subtract(
                      Duration(
                        minutes: prefs.getInt('ramadan_suhoor_minutes') ?? 45,
                      ),
                    )
                  : null,
              prefs.getBool('ramadan_reading') == true
                  ? DateTime(
                      day.date.year,
                      day.date.month,
                      day.date.day,
                      (prefs.getInt('ramadan_reading_minute') ?? 1200) ~/ 60,
                      (prefs.getInt('ramadan_reading_minute') ?? 1200) % 60,
                    )
                  : null,
            ];
            for (var j = 0; j < times.length; j++) {
              if (revision != _revision) return;
              final time = times[j];
              if (time == null || !time.isAfter(now)) continue;
              await plugin.zonedSchedule(
                id: 730000 + i * 2 + j,
                title: title,
                body: j == 0 ? suhoor : reading,
                scheduledDate: tz.TZDateTime.from(time, tz.local),
                notificationDetails: const NotificationDetails(
                  android: AndroidNotificationDetails(
                    'ramadan_reminders_v1',
                    'Ramadan reminders',
                  ),
                  iOS: DarwinNotificationDetails(),
                ),
                androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
                payload: j == 0 ? 'ramadan_home' : 'ramadan_plan',
              );
            }
          }
        });
  }
}

final ramadanSchedulerProvider = Provider(
  (ref) => RamadanNotificationScheduler(),
);

final ramadanNotificationsReadyProvider = StateProvider<bool>((ref) => false);
final ramadanNotificationCoordinatorProvider = Provider<void>((ref) {
  if (!ref.watch(ramadanNotificationsReadyProvider)) return;
  final enabled = ref.watch(ramadanFeaturesProvider).enabled;
  ref.watch(ramadanReminderSettingsProvider);
  final language = ref.watch(languageProvider);
  final l = lookupAppLocalizations(Locale(language.name));
  final dayState = enabled
      ? ref.watch(ramadanDaysProvider)
      : const AsyncData<List<RamadanDay>>([]);
  final days = dayState.isLoading || dayState.hasError
      ? <RamadanDay>[]
      : dayState.value ?? <RamadanDay>[];
  unawaited(
    ref
        .read(ramadanSchedulerProvider)
        .update(
          enabled,
          days,
          title: l.ramadanToday,
          suhoor: l.ramadanSuhoor,
          reading: l.ramadanReadingReminder,
        )
        .catchError((Object error) {
          AppLogger.logger.w('Ramadan scheduling failed: $error');
        }),
  );
});
