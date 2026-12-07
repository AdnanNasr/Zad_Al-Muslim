import 'package:zad_al_muslim/core/services/app_update/remote_config_refresh.dart';
import 'dart:async';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zad_al_muslim/core/services/app_update/app_update_providers.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_config.dart';

class FakeRemoteConfig extends Fake implements FirebaseRemoteConfig {
  final updates = StreamController<RemoteConfigUpdate>.broadcast();
  Map<String, dynamic> activated = {};
  Map<String, dynamic> fetched = {};
  Map<String, dynamic> defaults = {};
  bool offline = false;
  int fetchCount = 0;
  Completer<bool>? request;
  @override
  Future<void> ensureInitialized() async {}
  @override
  Future<void> setDefaults(Map<String, dynamic> values) async {
    defaults = values;
  }

  @override
  Future<void> setConfigSettings(RemoteConfigSettings settings) async {}
  @override
  bool getBool(String key) =>
      (activated[key] ?? defaults[key] ?? false) as bool;
  @override
  Stream<RemoteConfigUpdate> get onConfigUpdated => updates.stream;
  @override
  Future<bool> activate() async {
    activated = Map.of(fetched);
    return true;
  }

  @override
  Future<bool> fetchAndActivate() async {
    fetchCount++;
    if (request != null) return request!.future;
    if (offline) throw StateError('offline');
    return activate();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'shared refresh completes, coalesces overlapping calls and permits retry',
    () async {
      final remote = FakeRemoteConfig()..request = Completer<bool>();
      final first = RemoteConfigRefresh.fetch(remote);
      final second = RemoteConfigRefresh.fetch(remote);
      expect(identical(first, second), true);
      expect(remote.fetchCount, 1);
      remote.request!.complete(true);
      await Future.wait([first, second]);
      remote.request = null;
      await RemoteConfigRefresh.fetch(remote);
      expect(remote.fetchCount, 2);
      await remote.updates.close();
    },
  );
  test(
    'first offline start defaults false, cached values survive offline refresh',
    () async {
      final remote = FakeRemoteConfig()..offline = true;
      final container = ProviderContainer(
        overrides: [remoteConfigProvider.overrideWithValue(remote)],
      );
      addTearDown(() async {
        container.dispose();
        await remote.updates.close();
      });
      final config = container.read(ramadanFeaturesProvider.notifier);
      await config.initialize();
      await config.refresh();
      expect(container.read(ramadanFeaturesProvider).enabled, false);
      remote.activated = {
        'ramadan_enabled': true,
        'ramadan_last_ten_enabled': true,
      };
      await config.initialize();
      await config.refresh();
      expect(container.read(ramadanFeaturesProvider).lastTenEnabled, true);
    },
  );
  test(
    'realtime activation updates running app including last-ten-only state',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final remote = FakeRemoteConfig();
      final container = ProviderContainer(
        overrides: [remoteConfigProvider.overrideWithValue(remote)],
      );
      addTearDown(() async {
        container.dispose();
        await remote.updates.close();
      });
      await container.read(ramadanFeaturesProvider.notifier).initialize();
      for (final flags in [
        (true, false),
        (true, true),
        (false, true),
        (false, false),
      ]) {
        remote.fetched = {
          'ramadan_enabled': flags.$1,
          'ramadan_last_ten_enabled': flags.$2,
        };
        remote.updates.add(
          RemoteConfigUpdate({'ramadan_enabled', 'ramadan_last_ten_enabled'}),
        );
        await Future<void>.delayed(Duration.zero);
        final state = container.read(ramadanFeaturesProvider);
        expect(state.enabled, flags.$1);
        expect(state.lastTenEnabled, flags.$1 && flags.$2);
      }
    },
  );
}
