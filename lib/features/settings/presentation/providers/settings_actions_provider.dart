import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/env.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/common/providers/user_position_provider.dart';
import '../../../../core/common/providers/notifications/notification_commands.dart';
import '../../../../core/utils/location/location_locator.dart';
import '../../../../domain/entities/location.dart';
import '../../../../domain/usecases/recalculate_and_schedule_usecase.dart';
import '../../../pray_time/presentation/providers/pray_times_provider.dart';
import '../../../pray_time/presentation/providers/user_address_provider.dart';
import 'app_settings_provider.dart';

final settingsPackageInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);

class SettingsLinkUnavailable implements Exception {}

class SettingsExternalActions {
  String get storeLink =>
      Platform.isAndroid ? Env.androidAppLink : Env.iOSAppLink;
  bool get hasStoreLink =>
      Uri.tryParse(storeLink)?.scheme == 'https' &&
      !storeLink.contains('XXXXXXXX');
  Future<void> share() async {
    if (!hasStoreLink) throw SettingsLinkUnavailable();
    await SharePlus.instance.share(ShareParams(text: storeLink));
  }

  Future<void> rate() async {
    if (!hasStoreLink) throw SettingsLinkUnavailable();
    await InAppReview.instance.openStoreListing(
      appStoreId: Platform.isIOS
          ? Uri.parse(storeLink).pathSegments.last.replaceFirst('id', '')
          : null,
    );
  }
}

final settingsExternalActionsProvider = Provider(
  (ref) => SettingsExternalActions(),
);

class SettingsActions extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};
  Future<bool> run(String key, Future<void> Function() action) async {
    if (state.contains(key)) return false;
    state = {...state, key};
    try {
      await action();
      return true;
    } finally {
      state = {...state}..remove(key);
    }
  }

  void invalidatePrayerData() {
    ref.invalidate(todayPrayerTimesProvider);
    ref.invalidate(selectedDatePrayerTimesProvider);
    ref.invalidate(prayerTimesForDayProvider);
    ref.invalidate(userAddressProvider);
  }

  Future<void> deleteLocation() async {
    await sl<LocationLocatorImpl>().clearLocationData();
    ref.invalidate(userPositionProvider);
    invalidatePrayerData();
  }

  Future<void> updateLocation() async {
    final result = await sl<LocationLocatorImpl>().determinePosition();
    await result.fold(
      (failure) async {
        throw StateError(failure.message);
      },
      (position) async {
        ref.read(userPositionProvider.notifier).state = position;
        await sl<RecalculateAndScheduleUseCase>()(
          Location(
            latitude: position.latitude,
            longitude: position.longitude,
            timezone: (await FlutterTimezone.getLocalTimezone()).identifier,
          ),
        );
        invalidatePrayerData();
      },
    );
  }

  Future<void> _recalculateSavedLocation() async {
    // A changed Asr method must bypass the location/calculation-method cache too.
    await sl<SharedPreferences>().remove('last_prayer_calculation_method_key');
    final position = await sl<LocationLocatorImpl>().getLocationCoords();
    if (position != null) {
      await sl<RecalculateAndScheduleUseCase>()(
        Location(
          latitude: position.latitude,
          longitude: position.longitude,
          timezone: (await FlutterTimezone.getLocalTimezone()).identifier,
        ),
      );
    }
    invalidatePrayerData();
  }

  Future<void> calculationMethod(int index) async {
    await ref.read(appSettingsProvider.notifier).setCalculationMethod(index);
    await _recalculateSavedLocation();
  }

  Future<void> madhab(int index) async {
    await ref.read(appSettingsProvider.notifier).setMadhab(index);
    await _recalculateSavedLocation();
  }

  Future<void> reset() async {
    await ref.read(appSettingsProvider.notifier).resetSettings();
    await _recalculateSavedLocation();
    // Resetting saved reminder preferences must also cancel their native schedules.
    await ref.read(notificationCommandsProvider.notifier).sync();
  }
}

final settingsActionsProvider = NotifierProvider<SettingsActions, Set<String>>(
  SettingsActions.new,
);
