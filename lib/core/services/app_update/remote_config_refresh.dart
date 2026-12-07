import 'package:firebase_remote_config/firebase_remote_config.dart';

// Coalesce startup, resume, update checks and seasonal notification navigation.
class RemoteConfigRefresh {
  static final _active = <FirebaseRemoteConfig, Future<bool>>{};
  static Future<bool> fetch(FirebaseRemoteConfig config) =>
      _active[config] ??= config.fetchAndActivate().whenComplete(() {
        _active.remove(config);
      });
}
