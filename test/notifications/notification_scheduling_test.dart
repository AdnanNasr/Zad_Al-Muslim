import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/utils/notifications/notification_inbox_service.dart';
import 'package:zad_al_muslim/core/utils/notifications/notification_work_queue.dart';
import 'package:zad_al_muslim/domain/entities/prayer_time.dart';
import 'package:zad_al_muslim/domain/repositories/i_prayer_repository.dart';
import 'package:zad_al_muslim/domain/usecases/schedule_notifications_usecase.dart';
import 'package:zad_al_muslim/features/settings/presentation/providers/app_settings_provider.dart';
import 'package:zad_al_muslim/features/quran/presentation/providers/quran_settings_provider.dart';
import 'package:zad_al_muslim/infrastructure/repositories/notification_scheduler_impl.dart';

class _Repository extends Fake implements IPrayerRepository {
  @override
  Future<List<PrayerTime>> getPrayersForRange(
    DateTime from,
    DateTime to,
  ) async => [
    for (final name in PrayerName.values)
      PrayerTime(
        id: name.index,
        prayerName: name,
        time: DateTime.now().add(Duration(hours: name.index + 1)),
        localTimezone: 'UTC',
        date: DateTime.now(),
      ),
  ];
  @override
  Future<void> saveLastScheduleDate(DateTime date) async {}
}

class _Plugin extends Fake implements FlutterLocalNotificationsPlugin {
  final pending = <int>{10, 11, 9999, 730000};
  int schedules = 0;
  @override
  Future<List<PendingNotificationRequest>>
  pendingNotificationRequests() async => pending
      .map((id) => PendingNotificationRequest(id, null, null, null))
      .toList();
  @override
  Future<void> cancel({required int id, String? tag}) async {
    pending.remove(id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #zonedSchedule) {
      schedules++;
      pending.add(invocation.namedArguments[#id] as int);
      return Future<void>.value();
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(tz.initializeTimeZones);
  late SharedPreferences prefs;
  late _Plugin plugin;
  late NotificationInboxService inbox;
  final nativeCalls = <MethodCall>[];
  setUp(() async {
    SharedPreferences.setMockInitialValues({'keep_screen_awake_key': false});
    prefs = await SharedPreferences.getInstance();
    inbox = NotificationInboxService(prefs);
    plugin = _Plugin();
    sl.registerSingleton<NotificationInboxService>(inbox);
    sl.registerSingleton<ScheduleNotificationsUseCase>(
      ScheduleNotificationsUseCase(
        _Repository(),
        NotificationSchedulerImpl(plugin, prefs),
      ),
    );
    nativeCalls.clear();
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async {
            nativeCalls.add(call);
            return null;
          },
        );
  });
  tearDown(() async {
    inbox.notifications.dispose();
    await sl.reset();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          null,
        );
  });
  test(
    'Prayer toggles persist, cancel disabled requests and keep independent reminders',
    () async {
      final notifier = AppSettingsNotifier(prefs);
      await notifier.toggleFajrNotification();
      expect(notifier.state.fajrNotificationEnabled, false);
      final prayerIds = plugin.pending.where((id) => id >= 200000000).toList();
      expect(prayerIds.length, 4); // no Fajr, sunrise disabled by default
      expect(prayerIds.every((id) => id % 10 != 1 && id % 10 != 2), true);
      final restored = AppSettingsNotifier(prefs);
      expect(restored.state.fajrNotificationEnabled, false);
      await notifier.togglePrayerNotifications();
      expect(plugin.pending, {10, 11, 9999, 730000});
      await notifier.togglePrayerNotifications();
      final count = plugin.pending.length;
      await sl<ScheduleNotificationsUseCase>()(force: true);
      expect(plugin.pending.length, count);
      notifier.dispose();
      restored.dispose();
    },
  );
  test(
    'Rapid prayer toggles execute in order and the latest preference wins',
    () async {
      final notifier = AppSettingsNotifier(prefs);
      await Future.wait(
        List.generate(4, (_) => notifier.toggleFajrNotification()),
      );
      expect(notifier.state.fajrNotificationEnabled, true);
      expect(prefs.getBool('fajr_notif_key'), true);
      await Future.wait([
        notifier.togglePrayerNotifications(),
        notifier.togglePrayerNotifications(),
        notifier.togglePrayerNotifications(),
      ]);
      expect(notifier.state.prayerNotificationsEnabled, false);
      expect(plugin.pending, {10, 11, 9999, 730000});
      notifier.dispose();
    },
  );
  test(
    'Daily time reset persists as null and disabling cancels its native ID',
    () async {
      final notifier = AppSettingsNotifier(prefs);
      await notifier.setMorningAdkarTime('08:15');
      await notifier.toggleMorningAdkarReminder();
      expect(notifier.state.morningAdkarTime, '08:15');
      await notifier.toggleMorningAdkarReminder();
      expect(
        nativeCalls.any(
          (call) => call.method == 'cancel' && call.arguments['id'] == 10,
        ),
        true,
      );
      await notifier.setMorningAdkarTime(null);
      expect(notifier.state.morningAdkarTime, isNull);
      expect(prefs.getString('morning_adkar_time_key'), isNull);
      final restored = AppSettingsNotifier(prefs);
      expect(restored.state.morningAdkarReminder, false);
      expect(restored.state.morningAdkarTime, isNull);
      notifier.dispose();
      restored.dispose();
    },
  );
  test(
    'Quran reminder preserves its setting, clears automatic time and cancels',
    () async {
      final notifier = QuranSettingsNotifier(prefs);
      await notifier.setDailyReminderTime('09:20');
      await notifier.toggleDailyReminder();
      await notifier.toggleDailyReminder();
      await notifier.setDailyReminderTime(null);
      expect(notifier.state.dailyReminderTime, isNull);
      expect(notifier.state.isDailyReminderEnabled, false);
      expect(
        nativeCalls.any(
          (call) => call.method == 'cancel' && call.arguments['id'] == 9999,
        ),
        true,
      );
      final restored = QuranSettingsNotifier(prefs);
      expect(restored.state.dailyReminderTime, isNull);
      notifier.dispose();
      restored.dispose();
    },
  );
  test('A failed queued operation does not block the next change', () async {
    final events = <int>[];
    final gate = Completer<void>();
    final first = NotificationWorkQueue.run('test', () async {
      await gate.future;
      events.add(1);
      throw StateError('failed');
    });
    final observed = expectLater(first, throwsStateError);
    final second = NotificationWorkQueue.run('test', () async {
      events.add(2);
    });
    gate.complete();
    await observed;
    await second;
    expect(events, [1, 2]);
  });
}
