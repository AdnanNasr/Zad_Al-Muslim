import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/app_bootstrap.dart';
import 'package:zad_al_muslim/core/common/providers/user_position_provider.dart';
import 'package:zad_al_muslim/core/constants/shared_pref_keys.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/utils/location/location_locator.dart';
import 'package:zad_al_muslim/domain/entities/location.dart';
import 'package:zad_al_muslim/domain/repositories/i_notification_scheduler.dart';
import 'package:zad_al_muslim/domain/repositories/i_prayer_repository.dart';
import 'package:zad_al_muslim/domain/usecases/recalculate_and_schedule_usecase.dart';
import 'package:zad_al_muslim/domain/usecases/schedule_notifications_usecase.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/pray_times_provider.dart';

class _UnusedRepository implements IPrayerRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedScheduler implements INotificationScheduler {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecalculateSpy extends RecalculateAndScheduleUseCase {
  _RecalculateSpy()
    : super(
        _UnusedRepository(),
        ScheduleNotificationsUseCase(_UnusedRepository(), _UnusedScheduler()),
      );

  final locations = <Location>[];
  Future<void> Function()? action;

  @override
  Future<void> call(Location location) async {
    locations.add(location);
    await action?.call();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter_timezone');
  late ProviderContainer container;
  late SharedPreferences prefs;
  late _RecalculateSpy recalculate;

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(prefs);
    sl.registerSingleton<LocationLocatorImpl>(LocationLocatorImpl(prefs));
    recalculate = _RecalculateSpy();
    sl.registerSingleton<RecalculateAndScheduleUseCase>(recalculate);
    container = ProviderContainer();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => 'Europe/Berlin');
  });

  tearDown(() async {
    container.dispose();
    await sl.reset();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Future<void> saveLocation() async {
    await prefs.setDouble(SharedPrefKeys.lat, 52.52);
    await prefs.setDouble(SharedPrefKeys.long, 13.405);
  }

  test('fresh install starts without GPS, timezone or scheduling', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
          fail('Startup must not query the timezone');
        });
    expect(await AppBootstrap.restoreCachedLocation(container), isFalse);
    expect(container.read(userPositionProvider), isNull);
    expect(recalculate.locations, isEmpty);
  });

  test(
    'upgrade restores coordinates without starting notification plugins',
    () async {
      await saveLocation();
      recalculate.action = () async =>
          throw StateError('Plugin not initialized');
      expect(await AppBootstrap.restoreCachedLocation(container), isTrue);
      expect(container.read(userPositionProvider)!.latitude, 52.52);
      expect(container.read(userPositionProvider)!.longitude, 13.405);
      expect(recalculate.locations, isEmpty);
    },
  );

  test('startup restore does not wait for hung network or scheduler', () async {
    await saveLocation();
    final pending = Completer<void>();
    recalculate.action = () => pending.future;
    expect(
      await AppBootstrap.restoreCachedLocation(
        container,
      ).timeout(const Duration(seconds: 1)),
      isTrue,
    );
    expect(recalculate.locations, isEmpty);
    pending.complete();
  });

  test(
    'deferred refresh passes timezone identifier and saved coordinates',
    () async {
      await saveLocation();
      expect(
        await AppBootstrap.initCachedLocationAndPrayers(container),
        isTrue,
      );
      final location = recalculate.locations.single;
      expect(location.timezone, 'Europe/Berlin');
      expect(location.latitude, 52.52);
      expect(location.longitude, 13.405);
    },
  );

  test(
    'deferred scheduling failure preserves location and avoids permission prompt',
    () async {
      await saveLocation();
      recalculate.action = () async => throw StateError('Exact alarm denied');
      expect(
        await AppBootstrap.initCachedLocationAndPrayers(container),
        isTrue,
      );
      expect(container.read(userPositionProvider), isNotNull);
    },
  );

  test(
    'deferred refresh reloads prayer providers already read by the UI',
    () async {
      await saveLocation();
      container.dispose();
      var todayReads = 0;
      var selectedReads = 0;
      container = ProviderContainer(
        overrides: [
          todayPrayerTimesProvider.overrideWith((ref) async {
            todayReads++;
            return null;
          }),
          selectedDatePrayerTimesProvider.overrideWith((ref) async {
            selectedReads++;
            return null;
          }),
        ],
      );
      await container.read(todayPrayerTimesProvider.future);
      await container.read(selectedDatePrayerTimesProvider.future);
      await AppBootstrap.initCachedLocationAndPrayers(container);
      await container.read(todayPrayerTimesProvider.future);
      await container.read(selectedDatePrayerTimesProvider.future);
      expect(todayReads, 2);
      expect(selectedReads, 2);
    },
  );

  test('timezone platform failure preserves the restored location', () async {
    await saveLocation();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async {
          throw PlatformException(code: 'timezone_unavailable');
        });
    expect(await AppBootstrap.initCachedLocationAndPrayers(container), isTrue);
    expect(container.read(userPositionProvider), isNotNull);
    expect(recalculate.locations, isEmpty);
  });

  test(
    'no cached location does not calculate during deferred startup',
    () async {
      expect(
        await AppBootstrap.initCachedLocationAndPrayers(container),
        isFalse,
      );
      expect(recalculate.locations, isEmpty);
    },
  );
}
