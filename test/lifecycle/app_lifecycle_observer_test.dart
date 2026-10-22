import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/domain/entities/prayer_time.dart';
import 'package:zad_al_muslim/domain/repositories/i_notification_scheduler.dart';
import 'package:zad_al_muslim/domain/repositories/i_prayer_repository.dart';
import 'package:zad_al_muslim/domain/usecases/schedule_notifications_usecase.dart';
import 'package:zad_al_muslim/infrastructure/lifecycle/app_lifecycle_observer.dart';

class _UnusedRepository implements IPrayerRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedScheduler implements INotificationScheduler {
  @override
  Future<void> cancelAll() async {}
  @override
  Future<int> getScheduledCount() async => 0;
  @override
  Future<void> scheduleAll(List<PrayerTime> prayers) async {}
}

class _ScheduleSpy extends ScheduleNotificationsUseCase {
  _ScheduleSpy() : super(_UnusedRepository(), _UnusedScheduler());
  final forces = <bool>[];
  Future<void> Function()? action;

  @override
  Future<void> call({bool force = false}) async {
    forces.add(force);
    await action?.call();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late _ScheduleSpy schedule;
  late AppLifecycleObserver observer;
  var reconciliations = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    schedule = _ScheduleSpy();
    reconciliations = 0;
    observer = AppLifecycleObserver(
      scheduleNotificationsUseCase: schedule,
      sharedPreferences: prefs,
      readTimezone: () async => 'Europe/Berlin',
      reconcileInbox: () async => reconciliations++,
    );
  });

  test(
    'first resume forces scheduling and saves timezone after success',
    () async {
      final pending = Completer<void>();
      schedule.action = () => pending.future;
      final resumed = observer.handleResume();
      await Future<void>.delayed(Duration.zero);
      expect(prefs.getString('last_known_timezone'), isNull);
      pending.complete();
      await resumed;
      expect(schedule.forces, [true]);
      expect(reconciliations, 1);
      expect(prefs.getString('last_known_timezone'), 'Europe/Berlin');
    },
  );

  test('unchanged timezone preserves the scheduling interval guard', () async {
    await prefs.setString('last_known_timezone', 'Europe/Berlin');
    await observer.handleResume();
    expect(schedule.forces, [false]);
  });

  test(
    'native timezone uses its identifier rather than object description',
    () async {
      const channel = MethodChannel('flutter_timezone');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async => 'Europe/Berlin');
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });
      observer = AppLifecycleObserver(
        scheduleNotificationsUseCase: schedule,
        sharedPreferences: prefs,
        reconcileInbox: () async {},
      );
      await observer.handleResume();
      expect(prefs.getString('last_known_timezone'), 'Europe/Berlin');
      await observer.handleResume();
      expect(schedule.forces, [true, false]);
    },
  );

  test('travel to a different timezone forces rescheduling', () async {
    await prefs.setString('last_known_timezone', 'Asia/Riyadh');
    await observer.handleResume();
    expect(schedule.forces, [true]);
    expect(prefs.getString('last_known_timezone'), 'Europe/Berlin');
  });

  test(
    'repeated resumes share pending scheduling; later resume runs again',
    () async {
      final pending = Completer<void>();
      schedule.action = () => pending.future;
      final first = observer.handleResume();
      final second = observer.handleResume();
      expect(identical(first, second), isTrue);
      pending.complete();
      await Future.wait([first, second]);
      expect(schedule.forces, [true]);
      expect(reconciliations, 1);
      await observer.handleResume();
      expect(schedule.forces, [true, false]);
    },
  );

  test(
    'scheduling failure leaves timezone unchanged and allows retry',
    () async {
      schedule.action = () async =>
          throw StateError('Notifications unavailable');
      await observer.handleResume();
      expect(prefs.getString('last_known_timezone'), isNull);
      schedule.action = null;
      await observer.handleResume();
      expect(schedule.forces, [true, true]);
      expect(prefs.getString('last_known_timezone'), 'Europe/Berlin');
    },
  );

  test(
    'timezone plugin failure still reconciles inbox and allows retry',
    () async {
      var failing = true;
      observer = AppLifecycleObserver(
        scheduleNotificationsUseCase: schedule,
        sharedPreferences: prefs,
        readTimezone: () async {
          if (failing) throw StateError('Timezone plugin unavailable');
          return 'Europe/Berlin';
        },
        reconcileInbox: () async => reconciliations++,
      );
      await observer.handleResume();
      expect(schedule.forces, isEmpty);
      expect(reconciliations, 1);
      failing = false;
      await observer.handleResume();
      expect(schedule.forces, [true]);
    },
  );

  test('inbox failure does not prevent scheduling', () async {
    observer = AppLifecycleObserver(
      scheduleNotificationsUseCase: schedule,
      sharedPreferences: prefs,
      readTimezone: () async => 'Europe/Berlin',
      reconcileInbox: () async => throw const FormatException('Corrupted inbox'),
    );
    await observer.handleResume();
    expect(schedule.forces, [true]);
  });

  testWidgets(
    'binding lifecycle ignores background states and handles resume',
    (tester) async {
      tester.binding.addObserver(observer);
      addTearDown(() => tester.binding.removeObserver(observer));
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.detached,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      expect(schedule.forces, isEmpty);
      expect(reconciliations, 0);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(schedule.forces, [true]);
      expect(reconciliations, 1);
    },
  );
}
