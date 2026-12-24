import 'package:zad_al_muslim/core/common/providers/network_info_provider.dart';
import 'package:zad_al_muslim/core/utils/location/providers/service_status_provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:zad_al_muslim/core/common/providers/user_position_provider.dart';
import 'package:zad_al_muslim/core/constants/enums/my_enums.dart';
import 'package:zad_al_muslim/core/constants/routes.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/core/utils/location/location_locator.dart';
import 'package:zad_al_muslim/core/utils/location/providers/location_status_provider.dart';
import 'package:zad_al_muslim/domain/entities/location.dart' as domain_loc;
import 'package:zad_al_muslim/domain/usecases/recalculate_and_schedule_usecase.dart';
import 'package:zad_al_muslim/features/adhan/services/adhan_settings.dart';
import 'package:zad_al_muslim/features/settings/presentation/providers/app_settings_provider.dart';
import 'package:zad_al_muslim/features/settings/presentation/widgets/prayer_notification_selection_dialog.dart';
import '../widgets/manual_location_dialog.dart';
import '../widgets/prayer_schedule_view.dart';
import '../providers/pray_times_provider.dart';
import '../providers/next_prayer_provider.dart';
import '../providers/prayer_timeline_provider.dart';
import '../providers/prayer_adjustments_provider.dart';
import '../providers/user_address_provider.dart';

class PrayTimePage extends ConsumerStatefulWidget {
  const PrayTimePage({super.key});
  @override
  ConsumerState<PrayTimePage> createState() => _PrayTimePageState();
}

class _PrayTimePageState extends ConsumerState<PrayTimePage>
    with WidgetsBindingObserver {
  Future<void>? _locationTask;
  bool _hasShownLocationAlert = false;
  DateTime _observedDay = DateUtils.dateOnly(DateTime.now());
  late final AdhanSettings _settings;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settings = AdhanSettings(sl<SharedPreferences>());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkAndFetchLocation(refresh: true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final today = DateUtils.dateOnly(DateTime.now());
      if (DateUtils.isSameDay(ref.read(selectedDateProvider), _observedDay)) {
        _selectDate(today);
      }
      _observedDay = today;
      ref.invalidate(prayerClockProvider);
      ref.invalidate(todayPrayerTimesProvider);
      ref.invalidate(selectedDatePrayerTimesProvider);
      _checkAndFetchLocation(refresh: true);
    }
  }

  void _selectDate(DateTime date) {
    ref.read(selectedDateProvider.notifier).state = DateTime(
      date.year,
      date.month,
      date.day,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: ref.read(selectedDateProvider),
      firstDate: DateTime(now.year, now.month, now.day - 30),
      lastDate: DateTime(now.year, now.month, now.day + 30),
    );
    if (picked != null && mounted) _selectDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    ref.listen<NetworkInfoState>(networkInfoProvider, (previous, next) {
      if (next == NetworkInfoState.connected) {
        Future.microtask(() => _checkAndFetchLocation());
      }
    });

    ref.listen<AsyncValue<ServiceStatus>>(serviceStatusProvider, (
      previous,
      next,
    ) {
      if (next.value == ServiceStatus.enabled) {
        Future.microtask(() => _checkAndFetchLocation());
      }
    });

    ref.listen(locationStatusProvider, (previous, next) {
      final userPos = ref.read(userPositionProvider);
      if (userPos == null &&
          next.keys.isNotEmpty &&
          next.keys.first == LocationMessage.locationAllowed &&
          (previous == null ||
              previous.keys.isEmpty ||
              previous.keys.first != LocationMessage.locationAllowed)) {
        Future.microtask(() => _checkAndFetchLocation());
      }
    });

    final date = ref.watch(selectedDateProvider);
    final current = isToday(date);
    final times = ref.watch(selectedDatePrayerTimesProvider);
    final settings = ref.watch(appSettingsProvider);
    final adjustments = ref.watch(prayerAdjustmentsProvider).value;
    final address = ref.watch(userAddressProvider).value;
    final status = ref.watch(locationStatusProvider);
    ref.listen(
      prayerClockProvider.select((value) {
        final now = value.value;
        return now == null ? null : DateTime(now.year, now.month, now.day);
      }),
      (previous, next) {
        if (previous != null && next != null && previous != next) {
          final selected = ref.read(selectedDateProvider);
          if (selected.year == previous.year &&
              selected.month == previous.month &&
              selected.day == previous.day) {
            _selectDate(next);
          }
          _observedDay = next;
          ref.invalidate(selectedDatePrayerTimesProvider);
        }
      },
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.pray_times),
        actions: [
          IconButton(
            tooltip: l.prayerSettings,
            onPressed: () =>
                Navigator.of(context).pushNamed(Routes.settingsPage),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _checkAndFetchLocation(refresh: true);
          if (!mounted) return;
          ref.invalidate(selectedDatePrayerTimesProvider);
          ref.invalidate(prayerTimesForDayProvider);
        },
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                PrayerDateHeading(
                  date: date,
                  today: current,
                  onPrevious: canGoBack(date)
                      ? () => _selectDate(
                          DateTime(date.year, date.month, date.day - 1),
                        )
                      : null,
                  onNext: canGoForward(date)
                      ? () => _selectDate(
                          DateTime(date.year, date.month, date.day + 1),
                        )
                      : null,
                  onPick: _pickDate,
                  onToday: () => _selectDate(DateTime.now()),
                ),
                const SizedBox(height: 12),
                if (current)
                  PrayerHero(use24: settings.use24HourFormat)
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      l.prayerOtherDay,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Semantics(
                  label: l.prayerLocation,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 20,
                        color: c.secondary,
                      ),
                      Text(
                        address == null
                            ? l.prayerLocationHint
                            : [
                                address.locality,
                                address.country,
                              ].where((part) => part.isNotEmpty).join(', '),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: _chooseManualLocation,
                        child: Text(l.prayerManualLocation),
                      ),
                      IconButton(
                        tooltip: l.prayerUpdateLocation,
                        onPressed: () => _checkAndFetchLocation(refresh: true),
                        icon: const Icon(Icons.my_location_rounded),
                      ),
                    ],
                  ),
                ),
                if (status.isNotEmpty &&
                    status.keys.first != LocationMessage.locationAllowed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      switch (status.keys.first) {
                        LocationMessage.loading => l.prayerLocationLoading,
                        LocationMessage.locationNotAllowed ||
                        LocationMessage.locationNotAllowedEver =>
                          l.prayerLocationDenied,
                        LocationMessage.locationDisabled => l.prayerGpsDisabled,
                        _ => l.prayerLocationError,
                      },
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (status.containsKey(LocationMessage.locationNotAllowed) ||
                    status.containsKey(LocationMessage.locationNotAllowedEver))
                  TextButton(
                    onPressed: Geolocator.openAppSettings,
                    child: Text(l.prayerDeviceSettings),
                  ),
                if (status.containsKey(LocationMessage.locationDisabled))
                  TextButton(
                    onPressed: Geolocator.openLocationSettings,
                    child: Text(l.prayerGpsSettings),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l.prayerSchedule,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (adjustments?.hasAnyAdjustment == true)
                      TextButton.icon(
                        onPressed: _resetAdjustments,
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: Text(l.prayerReset),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                times.when(
                  data: (entity) => entity == null
                      ? _empty(l.prayerUnavailable)
                      : PrayerSchedule(
                          entity: entity,
                          currentDay: current,
                          use24: settings.use24HourFormat,
                          enabled:
                              [
                                    settings.fajrNotificationEnabled,
                                    settings.sunriseNotificationEnabled,
                                    settings.dhuhrNotificationEnabled,
                                    settings.asrNotificationEnabled,
                                    settings.maghribNotificationEnabled,
                                    settings.ishaNotificationEnabled,
                                  ]
                                  .map(
                                    (value) =>
                                        settings.prayerNotificationsEnabled &&
                                        value,
                                  )
                                  .toList(),
                          offsets: prayerKeys
                              .map((key) => adjustments?.getOffset(key) ?? 0)
                              .toList(),
                          onNotification: _notificationSettings,
                          onAdjust: _adjust,
                        ),
                  loading: () => Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const LinearProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(l.homePrayerLoading),
                      ],
                    ),
                  ),
                  error: (_, _) => _empty(l.homePrayerError),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(Routes.settingsPage),
                  icon: const Icon(Icons.settings_outlined),
                  label: Text(l.prayerSettings),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty(String message) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(
            Icons.location_off_outlined,
            size: 36,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonal(
                onPressed: () => _checkAndFetchLocation(refresh: true),
                child: Text(l.prayerUpdateLocation),
              ),
              OutlinedButton(
                onPressed: _chooseManualLocation,
                child: Text(l.prayerManualLocation),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _notificationSettings() {
    showDialog<void>(
      context: context,
      builder: (_) => PrayerNotificationSelectionDialog(
        mode: _settings.mode,
        reciterId: _settings.reciter.id,
        settings: _settings,
      ),
    );
  }

  Future<void> _adjust(String key, int offset) async {
    final l = AppLocalizations.of(context)!;
    var value = offset;
    final result = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${l.prayerAdjust} · ${prayerLabel(l, key)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text(l.prayerAdjustHint),
                const SizedBox(height: 16),
                Text(
                  '${value > 0 ? '+' : ''}$value',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                Slider(
                  value: value.toDouble(),
                  min: -60,
                  max: 60,
                  divisions: 120,
                  label: '$value',
                  onChanged: (next) => update(() => value = next.round()),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  children: [
                    IconButton(
                      tooltip: '-1',
                      onPressed: value > -60
                          ? () => update(() => value--)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    IconButton(
                      tooltip: '+1',
                      onPressed: value < 60
                          ? () => update(() => value++)
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.pop(context, value),
                  child: Text(l.prayerSave),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l.prayerCancel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    await _save(
      () => ref
          .read(prayerAdjustmentsProvider.notifier)
          .updateOffset(key, result),
    );
  }

  Future<void> _save(Future<void> Function() action) async {
    try {
      await action();
      if (!mounted) return;
      ref.invalidate(todayPrayerTimesProvider);
      ref.invalidate(selectedDatePrayerTimesProvider);
      ref.invalidate(prayerTimesForDayProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.prayerSaveError),
          ),
        );
      }
    }
  }

  Future<void> _resetAdjustments() async {
    final l = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.prayerReset),
        content: Text(l.prayerResetHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.prayerCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.prayerReset),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _save(
        () => ref.read(prayerAdjustmentsProvider.notifier).resetAllOffsets(),
      );
    }
  }

  Future<void> _checkAndFetchLocation({bool refresh = false}) {
    return _locationTask ??= _fetchLocation(refresh: refresh).whenComplete(() {
      _locationTask = null;
    });
  }

  Future<void> _fetchLocation({required bool refresh}) async {
    if (!mounted) return;
    final prefs = sl<SharedPreferences>();
    if (prefs.getBool('is_location_deleted') == true) {
      if (!_hasShownLocationAlert) {
        _hasShownLocationAlert = true;
        _showLocationDeletedAlert();
      }
      return;
    }
    if (!refresh && ref.read(userPositionProvider) != null) return;
    ref.read(locationStatusProvider.notifier).setStatus({
      LocationMessage.loading: AppLocalizations.of(
        context,
      )!.prayerLocationLoading,
    });
    try {
      final result = await sl<LocationLocatorImpl>().determinePosition();
      if (!mounted) return;
      await result.fold(
        (failure) async {
          ref.read(locationStatusProvider.notifier).setStatus({
            LocationMessage.error: failure.message,
          });
        },
        (position) async {
          ref.read(userPositionProvider.notifier).state = position;
          await _calculateForCoordinates(position.latitude, position.longitude);
          if (mounted) {
            ref.read(locationStatusProvider.notifier).clearStatus();
          }
        },
      );
    } catch (_) {
      if (mounted) {
        ref.read(locationStatusProvider.notifier).setStatus({
          LocationMessage.error: AppLocalizations.of(
            context,
          )!.prayerLocationError,
        });
      }
    }
    if (!mounted) return;
    ref.invalidate(todayPrayerTimesProvider);
    ref.invalidate(selectedDatePrayerTimesProvider);
    ref.invalidate(userAddressProvider);
    ref.invalidate(prayerTimesForDayProvider);
  }

  Future<void> _chooseManualLocation() async {
    final selection = await showDialog<ManualLocationSelection>(
      context: context,
      builder: (_) => const ManualLocationDialog(),
    );
    if (selection == null || !mounted) return;
    await sl<LocationLocatorImpl>().saveManualLocation(
      selection.latitude,
      selection.longitude,
      selection.city,
    );
    if (!mounted) return;
    _hasShownLocationAlert = false;
    final position = await sl<LocationLocatorImpl>().getLocationCoords();
    if (!mounted) return;
    ref.read(userPositionProvider.notifier).state = position;
    ref.read(locationStatusProvider.notifier).setStatus({
      LocationMessage.loading: AppLocalizations.of(
        context,
      )!.prayerLocationLoading,
    });
    try {
      await _calculateForCoordinates(selection.latitude, selection.longitude);
      if (mounted) {
        ref.read(locationStatusProvider.notifier).clearStatus();
      }
    } catch (_) {
      if (mounted) {
        ref.read(locationStatusProvider.notifier).setStatus({
          LocationMessage.error: AppLocalizations.of(
            context,
          )!.prayerLocationError,
        });
      }
    }
    if (!mounted) return;
    ref.invalidate(todayPrayerTimesProvider);
    ref.invalidate(selectedDatePrayerTimesProvider);
    ref.invalidate(userAddressProvider);
    ref.invalidate(prayerTimesForDayProvider);
  }

  Future<void> _calculateForCoordinates(
    double latitude,
    double longitude,
  ) async {
    await sl<RecalculateAndScheduleUseCase>()(
      domain_loc.Location(
        latitude: latitude,
        longitude: longitude,
        timezone: (await FlutterTimezone.getLocalTimezone()).identifier,
      ),
    );
  }

  void _showLocationDeletedAlert() {
    final l = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.prayerLocation),
        content: Text(l.prayerLocationDeleted),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.homeClose),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await sl<SharedPreferences>().setBool(
                'is_location_deleted',
                false,
              );
              if (mounted) await _checkAndFetchLocation(refresh: true);
            },
            child: Text(l.prayerUpdateLocation),
          ),
        ],
      ),
    );
  }
}
