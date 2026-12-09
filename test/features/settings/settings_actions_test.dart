import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/constants/shared_pref_keys.dart';
import 'package:zad_al_muslim/core/common/providers/notifications/notification_commands.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/errors/failures.dart';
import 'package:zad_al_muslim/core/utils/location/location_locator.dart';
import 'package:zad_al_muslim/domain/entities/location.dart';
import 'package:zad_al_muslim/domain/usecases/recalculate_and_schedule_usecase.dart';
import 'package:zad_al_muslim/features/settings/presentation/providers/app_settings_provider.dart';
import 'package:zad_al_muslim/features/settings/presentation/providers/settings_actions_provider.dart';

class RecordingLocation extends LocationLocatorImpl {
  RecordingLocation(super.preferences);
  int gpsRequests = 0;
  int deletions = 0;
  bool fail = false;
  @override
  Future<Either<Failure, Position>> determinePosition() async {
    gpsRequests++;
    if (fail) return Left(LocationFailure('unavailable'));
    return Right(
      Position(
        latitude: 52.5,
        longitude: 13.4,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      ),
    );
  }

  @override
  Future<void> clearLocationData() async {
    deletions++;
    await super.clearLocationData();
  }
}

class RecordingRecalculation extends Fake
    implements RecalculateAndScheduleUseCase {
  final locations = <Location>[];
  @override
  Future<void> call(Location location) async {
    locations.add(location);
  }
}

class RecordingSync extends NotificationCommands {
  int count = 0;
  @override
  Future<void> sync() async {
    count++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late ProviderContainer container;
  late RecordingLocation locator;
  late RecordingRecalculation recalculate;
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      SharedPrefKeys.lat: 52.5,
      SharedPrefKeys.long: 13.4,
      'adkar_font_size_key': 30.0,
      'use_24_hour_format_key': true,
      'last_prayer_calculation_method_key': 1,
    });
    prefs = await SharedPreferences.getInstance();
    locator = RecordingLocation(prefs);
    recalculate = RecordingRecalculation();
    sl.registerSingleton<SharedPreferences>(prefs);
    sl.registerSingleton<LocationLocatorImpl>(locator);
    sl.registerSingleton<RecalculateAndScheduleUseCase>(recalculate);
    container = ProviderContainer(
      overrides: [notificationCommandsProvider.overrideWith(RecordingSync.new)],
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_timezone'),
          (_) async => 'Europe/Berlin',
        );
  });
  tearDown(() async {
    container.dispose();
    await sl.reset();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_timezone'),
          null,
        );
  });
  test(
    'Location refresh uses IANA timezone identifier and propagates failures',
    () async {
      final actions = container.read(settingsActionsProvider.notifier);
      await actions.updateLocation();
      expect(recalculate.locations.single.timezone, 'Europe/Berlin');
      expect(recalculate.locations.single.latitude, 52.5);
      locator.fail = true;
      await expectLater(actions.updateLocation(), throwsStateError);
    },
  );
  test(
    'Calculation and Asr selections retain keys and recalculate cached coordinates without GPS',
    () async {
      final actions = container.read(settingsActionsProvider.notifier);
      await actions.calculationMethod(8);
      await actions.madhab(1);
      expect(prefs.getInt('calculation_method_key'), 8);
      expect(prefs.getInt('madhab_key'), 1);
      expect(prefs.getInt('last_prayer_calculation_method_key'), isNull);
      expect(locator.gpsRequests, 0);
      expect(recalculate.locations.length, 2);
      final restored = AppSettingsNotifier(prefs);
      expect(restored.state.calculationMethodIndex, 8);
      expect(restored.state.madhabIndex, 1);
      restored.dispose();
    },
  );
  test('Deleting location preserves unrelated preferences', () async {
    await container.read(settingsActionsProvider.notifier).deleteLocation();
    expect(prefs.getDouble(SharedPrefKeys.lat), isNull);
    expect(prefs.getBool('is_location_deleted'), true);
    expect(prefs.getDouble('adkar_font_size_key'), 30);
  });
  test(
    'Reset applies default preferences and synchronizes notification schedules',
    () async {
      await container.read(settingsActionsProvider.notifier).reset();
      final settings = container.read(appSettingsProvider);
      expect(settings.adkarFontSize, 24);
      expect(settings.use24HourFormat, false);
      expect(
        (container.read(notificationCommandsProvider.notifier) as RecordingSync)
            .count,
        1,
      );
      expect(recalculate.locations.length, 1);
    },
  );
  test(
    'Busy actions suppress duplicate taps and recover after errors',
    () async {
      final actions = container.read(settingsActionsProvider.notifier);
      final gate = Completer<void>();
      final first = actions.run('location', () => gate.future);
      expect(container.read(settingsActionsProvider), {'location'});
      expect(
        await actions.run('location', () async => fail('duplicate action')),
        false,
      );
      gate.complete();
      expect(await first, true);
      await expectLater(
        actions.run('location', () async {
          throw StateError('failed');
        }),
        throwsStateError,
      );
      expect(container.read(settingsActionsProvider), isEmpty);
    },
  );
  test(
    'Placeholder iOS store links fail explicitly before launching or sharing',
    () async {
      final external = _UnavailableStore();
      expect(external.hasStoreLink, false);
      await expectLater(
        external.rate(),
        throwsA(isA<SettingsLinkUnavailable>()),
      );
      await expectLater(
        external.share(),
        throwsA(isA<SettingsLinkUnavailable>()),
      );
    },
  );
}

class _UnavailableStore extends SettingsExternalActions {
  @override
  String get storeLink => 'https://apps.apple.com/app/idXXXXXXXXXX';
}
