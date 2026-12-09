import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/utils/notifications/notification_inbox_service.dart';
import 'package:zad_al_muslim/infrastructure/repositories/notification_scheduler_impl.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:zad_al_muslim/features/ramadan/ramadan_model.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_notifications.dart';

class RecordingNotifications extends Fake
    implements FlutterLocalNotificationsPlugin {
  final pending = <int, Map<Symbol, dynamic>>{202702081: {}};
  final cancelled = <int>[];
  @override
  Future<void> cancel({required int id, String? tag}) async {
    cancelled.add(id);
    pending.remove(id);
  }

  @override
  Future<List<PendingNotificationRequest>>
  pendingNotificationRequests() async => pending.keys
      .map((id) => PendingNotificationRequest(id, null, null, null))
      .toList();
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #zonedSchedule) {
      pending[invocation.namedArguments[#id] as int] =
          invocation.namedArguments;
      return Future<void>.value();
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(tz.initializeTimeZones);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sl.registerSingleton<NotificationInboxService>(
      NotificationInboxService(await SharedPreferences.getInstance()),
    );
  });
  tearDown(() async {
    sl<NotificationInboxService>().notifications.dispose();
    await sl.reset();
  });
  final now = DateTime(2027, 2, 8);
  final days = List.generate(
    7,
    (i) => RamadanDay(
      DateTime(2027, 2, 8 + i),
      DateTime(2027, 2, 8 + i, 5),
      DateTime(2027, 2, 8 + i, 18),
    ),
  );
  test(
    'independent reminders, replacement, updated Fajr and seasonal-only cancellation',
    () async {
      SharedPreferences.setMockInitialValues({
        'ramadan_suhoor': true,
        'ramadan_reading': true,
        'ramadan_suhoor_minutes': 45,
        'ramadan_reading_minute': 1200,
      });
      final prefs = await SharedPreferences.getInstance();
      final plugin = RecordingNotifications();
      final scheduler = RamadanNotificationScheduler(
        plugin: plugin,
        preferences: prefs,
        clock: () => now,
      );
      Future<void> update(bool enabled, List<RamadanDay> data) =>
          scheduler.update(
            enabled,
            data,
            title: 'Ramadan',
            suhoor: 'Suhoor',
            reading: 'Reading',
          );
      await update(true, days);
      expect(plugin.pending.length, 15);
      final scheduled = plugin.pending[730000]![#scheduledDate] as DateTime;
      expect(
        scheduled.isAtSameMomentAs(
          days.first.fajr!.subtract(const Duration(minutes: 45)),
        ),
        true,
      );
      await update(true, days);
      expect(plugin.pending.length, 15);
      await prefs.setBool('ramadan_reading', false);
      await update(true, days);
      expect(plugin.pending.length, 8);
      final changed = [
        RamadanDay(
          days.first.date,
          DateTime(2027, 2, 8, 5, 10),
          days.first.maghrib,
        ),
        ...days.skip(1),
      ];
      await update(true, changed);
      expect(
        (plugin.pending[730000]![#scheduledDate] as DateTime).isAtSameMomentAs(
          changed.first.fajr!.subtract(const Duration(minutes: 45)),
        ),
        true,
      );
      await update(false, changed);
      expect(plugin.pending.keys, [202702081]);
      expect(plugin.cancelled.every(isRamadanNotification), true);
    },
  );
  test('regular prayer refresh keeps Ramadan and other reminders', () async {
    SharedPreferences.setMockInitialValues({});
    final plugin = RecordingNotifications();
    plugin.pending[730000] = {};
    plugin.pending[99] = {};
    final scheduler = NotificationSchedulerImpl(
      plugin,
      await SharedPreferences.getInstance(),
    );
    await scheduler.cancelAll();
    expect(plugin.pending.keys, containsAll([730000, 99]));
    expect(plugin.pending.containsKey(202702081), false);
  });
  test(
    'disabled update wins over queued enable and missing times never fabricate suhoor',
    () async {
      SharedPreferences.setMockInitialValues({'ramadan_suhoor': true});
      final plugin = RecordingNotifications();
      final scheduler = RamadanNotificationScheduler(
        plugin: plugin,
        preferences: await SharedPreferences.getInstance(),
        clock: () => now,
      );
      final enable = scheduler.update(
        true,
        days,
        title: '',
        suhoor: '',
        reading: '',
      );
      final disable = scheduler.update(
        false,
        [],
        title: '',
        suhoor: '',
        reading: '',
      );
      await Future.wait([enable, disable]);
      expect(plugin.pending.keys, [202702081]);
      await scheduler.update(
        true,
        [RamadanDay(now, null, null)],
        title: '',
        suhoor: '',
        reading: '',
      );
      expect(plugin.pending.keys, [202702081]);
    },
  );
  test(
    'No seasonal schedules survive outside Ramadan even if remote config remains enabled',
    () async {
      SharedPreferences.setMockInitialValues({
        'ramadan_suhoor': true,
        'ramadan_reading': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final plugin = RecordingNotifications();
      plugin.pending[730000] = {};
      final scheduler = RamadanNotificationScheduler(
        plugin: plugin,
        preferences: prefs,
        clock: () => DateTime(2026, 12, 9),
      );
      await scheduler.update(
        true,
        [
          RamadanDay(
            DateTime(2026, 12, 9),
            DateTime(2026, 12, 9, 5),
            DateTime(2026, 12, 9, 18),
          ),
        ],
        title: '',
        suhoor: '',
        reading: '',
      );
      expect(plugin.pending.keys, [202702081]);
      expect(prefs.getBool('ramadan_suhoor'), true);
      expect(prefs.getBool('ramadan_reading'), true);
    },
  );
}
