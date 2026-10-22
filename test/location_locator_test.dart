import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/utils/location/location_locator.dart';

Position position({
  double latitude = 52.52,
  double accuracy = 100,
  Duration age = Duration.zero,
}) => Position(
  latitude: latitude,
  longitude: 13.405,
  timestamp: DateTime.now().subtract(age),
  accuracy: accuracy,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

class _LocationPlatform extends GeolocatorPlatform {
  bool enabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  Position? last;
  int currentCalls = 0;
  int lastCalls = 0;
  int permissionRequests = 0;
  LocationSettings? settings;
  Future<Position> Function()? request;

  @override
  Future<bool> isLocationServiceEnabled() async => enabled;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() async {
    permissionRequests++;
    return permission;
  }

  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async {
    lastCalls++;
    return last;
  }

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) {
    currentCalls++;
    settings = locationSettings;
    return request?.call() ?? Future.value(position());
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GeolocatorPlatform original;
  late _LocationPlatform platform;
  late LocationLocatorImpl locator;

  setUp(() async {
    original = GeolocatorPlatform.instance;
    platform = _LocationPlatform();
    GeolocatorPlatform.instance = platform;
    SharedPreferences.setMockInitialValues({});
    locator = LocationLocatorImpl(await SharedPreferences.getInstance());
  });
  tearDown(() => GeolocatorPlatform.instance = original);

  test('concurrent requests share a single GPS request', () async {
    final pending = Completer<Position>();
    platform.request = () => pending.future;
    final first = locator.determinePosition();
    final second = locator.determinePosition();
    expect(identical(first, second), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(platform.currentCalls, 1);
    pending.complete(position());
    expect((await first).isRight(), isTrue);
    expect((await second).isRight(), isTrue);
  });

  test('recent accurate device position avoids requesting a new fix', () async {
    platform.last = position(age: const Duration(hours: 1));
    expect((await locator.determinePosition()).isRight(), isTrue);
    expect(platform.currentCalls, 0);
    expect((await locator.getLocationCoords())!.latitude, 52.52);
  });

  for (final sample in [
    ('stale', const Duration(days: 2), 100.0),
    ('inaccurate', Duration.zero, 5000.0),
    ('unknown accuracy', Duration.zero, 0.0),
    ('future timestamp', const Duration(hours: -1), 100.0),
  ]) {
    test('${sample.$1} device position requires a new fix', () async {
      platform.last = position(age: sample.$2, accuracy: sample.$3);
      await locator.determinePosition();
      expect(platform.currentCalls, 1);
    });
  }

  test(
    'fresh request uses balanced accuracy and a bounded 30 second wait',
    () async {
      await locator.determinePosition();
      expect(platform.settings!.accuracy, LocationAccuracy.medium);
      expect(platform.settings!.timeLimit, const Duration(seconds: 30));
    },
  );

  test('timeout falls back to saved coordinates without internet', () async {
    await locator.saveLocationCoords(21.42, 39.82);
    platform.request = () async => throw TimeoutException('No fix');
    final result = await locator.determinePosition();
    expect(result.fold((_) => null, (p) => p.latitude), 21.42);
  });

  test(
    'timeout offers retry and releases pending request for the next attempt',
    () async {
      platform.request = () async => throw TimeoutException('No fix');
      final failure = await locator.determinePosition();
      expect(failure.fold((f) => f.message, (_) => ''), contains('يدويًا'));
      platform.request = null;
      expect((await locator.determinePosition()).isRight(), isTrue);
      expect(platform.currentCalls, 2);
    },
  );

  test(
    'disabled GPS uses saved location; fresh install receives an error',
    () async {
      platform.enabled = false;
      expect((await locator.determinePosition()).isLeft(), isTrue);
      await locator.saveLocationCoords(21.42, 39.82);
      expect((await locator.determinePosition()).isRight(), isTrue);
      expect(platform.currentCalls, 0);
    },
  );

  test('permanently denied permission never starts a GPS request', () async {
    platform.permission = LocationPermission.deniedForever;
    expect((await locator.determinePosition()).isLeft(), isTrue);
    expect(platform.permissionRequests, 0);
    expect(platform.currentCalls, 0);
  });

  test('manual selection survives resumes with GPS disabled', () async {
    await locator.saveManualLocation(21.42, 39.82, 'مكة');
    platform.enabled = false;
    final result = await locator.determinePosition();
    expect(result.fold((_) => null, (p) => p.latitude), 21.42);
    expect((await locator.getAddress())['locality'], 'مكة');
    expect(platform.currentCalls, 0);
  });

  test('late GPS response cannot overwrite a manually selected city', () async {
    final pending = Completer<Position>();
    platform.request = () => pending.future;
    final request = locator.determinePosition();
    await Future<void>.delayed(Duration.zero);
    await locator.saveManualLocation(21.42, 39.82, 'مكة');
    pending.complete(position());
    final result = await request;
    expect(result.fold((_) => null, (p) => p.latitude), 21.42);
    expect((await locator.getLocationCoords())!.latitude, 21.42);
  });

  test(
    'deleting location prevents a late GPS response from saving it again',
    () async {
      final pending = Completer<Position>();
      platform.request = () => pending.future;
      final request = locator.determinePosition();
      await Future<void>.delayed(Duration.zero);
      await locator.clearLocationData();
      pending.complete(position());
      expect((await request).isLeft(), isTrue);
      expect(await locator.getLocationCoords(), isNull);
    },
  );

  test('manual coordinates reject invalid ranges', () async {
    await expectLater(
      locator.saveManualLocation(91, 20, 'Invalid'),
      throwsArgumentError,
    );
    await expectLater(
      locator.saveManualLocation(20, double.nan, 'Invalid'),
      throwsArgumentError,
    );
  });
}
