import '../../core/services/app_update/remote_config_refresh.dart';
import 'dart:async';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/app_update/app_update_providers.dart';
import '../../core/utils/log/app_logger.dart';
import 'ramadan_model.dart';

const ramadanDefaults = {
  'ramadan_enabled': false,
  'ramadan_last_ten_enabled': false,
};
final ramadanFeaturesProvider =
    NotifierProvider<RamadanConfig, RamadanFeatures>(RamadanConfig.new);

class RamadanConfig extends Notifier<RamadanFeatures> {
  StreamSubscription<RemoteConfigUpdate>? _subscription;
  Future<void>? _refresh;
  FirebaseRemoteConfig? get _remote => ref.read(remoteConfigProvider);
  @override
  RamadanFeatures build() {
    ref.onDispose(() => _subscription?.cancel());
    return const RamadanFeatures();
  }

  void applyActivated() {
    final rc = _remote;
    state = RamadanFeatures(
      enabled: rc?.getBool('ramadan_enabled') ?? false,
      lastTen: rc?.getBool('ramadan_last_ten_enabled') ?? false,
    );
  }

  Future<void> initialize() async {
    final rc = _remote;
    if (rc == null) return;
    try {
      await rc.ensureInitialized();
      applyActivated();
      await rc.setDefaults(ramadanDefaults);
      await rc.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 15),
          minimumFetchInterval: const Duration(hours: 6),
        ),
      );
      applyActivated();
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        _subscription ??= rc.onConfigUpdated.listen((_) async {
          try {
            await rc.activate();
            applyActivated();
          } catch (e) {
            AppLogger.logger.w('Ramadan activation: $e');
          }
        }, onError: (Object e) => AppLogger.logger.w('Ramadan realtime: $e'));
      }
    } catch (e) {
      AppLogger.logger.w('Ramadan cached config: $e');
    }
  }

  Future<void> refresh() =>
      _refresh ??= _fetch().whenComplete(() => _refresh = null);
  Future<void> _fetch() async {
    try {
      final remote = _remote;
      if (remote != null) await RemoteConfigRefresh.fetch(remote);
    } catch (e) {
      AppLogger.logger.w('Ramadan fetch: $e');
    }
    applyActivated();
  }
}
