import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../di/injection_container.dart';
import '../../../l10n/app_localizations.dart';
import '../../providers/notifications/notification_access_provider.dart';
import '../../providers/notifications/notification_commands.dart';
import '../../../../features/adhan/presentation/widgets/adhan_settings_dialog.dart';
import '../../../../features/pray_time/presentation/widgets/prayer_schedule_view.dart'
    show prayerLabel;
import '../../../../features/pray_time/presentation/providers/prayer_timeline_provider.dart'
    show prayerKeys;
import '../../../../features/settings/presentation/providers/app_settings_provider.dart';
import '../../../../features/quran/presentation/providers/quran_settings_provider.dart';
import '../../../../features/ramadan/ramadan_config.dart';
import '../../../../features/ramadan/ramadan_notifications.dart';
import '../../../../features/ramadan/ramadan_providers.dart';
import '../../../../features/ramadan/ramadan_widgets.dart';
import '../../../notification_sound/notification_sound_settings_dialog.dart';

Future<void> changeNotification(
  BuildContext context,
  WidgetRef ref,
  String key,
  Future<void> Function() action,
) async {
  final success = await ref
      .read(notificationCommandsProvider.notifier)
      .run(key, action);
  if (!success && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.notificationsError)),
    );
  }
}

class NotificationGroup extends StatelessWidget {
  const NotificationGroup({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Material(
            color: theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class NotificationControl extends StatelessWidget {
  const NotificationControl({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.value,
    this.onChanged,
    this.onTap,
    this.footer,
  });
  final String title;
  final String? subtitle;
  final IconData icon;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onTap;
  final Widget? footer;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: c.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: c.onSurfaceVariant,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (value != null)
                  Semantics(
                    label: title,
                    child: Switch(value: value!, onChanged: onChanged),
                  )
                else if (onTap != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    textDirection: Directionality.of(context),
                    color: c.onSurfaceVariant,
                  ),
              ],
            ),
            if (footer != null) ...[const SizedBox(height: 8), footer!],
          ],
        ),
      ),
    );
  }
}

class NotificationOverview extends ConsumerWidget {
  const NotificationOverview({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final access = ref.watch(notificationAccessProvider);
    final prayerCount = ref.watch(
      appSettingsProvider.select(
        (s) => s.prayerNotificationsEnabled
            ? [
                s.fajrNotificationEnabled,
                s.sunriseNotificationEnabled,
                s.dhuhrNotificationEnabled,
                s.asrNotificationEnabled,
                s.maghribNotificationEnabled,
                s.ishaNotificationEnabled,
              ].where((value) => value).length
            : 0,
      ),
    );
    final dailyCount = ref.watch(
      appSettingsProvider.select(
        (s) =>
            (s.morningAdkarReminder ? 1 : 0) + (s.eveningAdkarReminder ? 1 : 0),
      ),
    );
    final quran = ref.watch(
      quranSettingsProvider.select((s) => s.isDailyReminderEnabled),
    );
    final seasonal = ref.watch(ramadanFeaturesProvider).enabled;
    var seasonalCount = 0;
    if (seasonal) {
      ref.watch(ramadanReminderSettingsProvider);
      final prefs = sl<SharedPreferences>();
      seasonalCount =
          (prefs.getBool('ramadan_suhoor') == true ? 1 : 0) +
          (prefs.getBool('ramadan_reading') == true ? 1 : 0);
    }
    final count = NumberFormat.decimalPattern(
      l.localeName,
    ).format(prayerCount + dailyCount + (quran ? 1 : 0) + seasonalCount);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.primaryContainer,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.notificationsOverview,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: c.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: l.notificationsPermission,
                icon: Icon(
                  Icons.info_outline_rounded,
                  color: c.onPrimaryContainer,
                  size: 20,
                ),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l.notificationsTitle),
                    content: Text(l.notificationsPreferencesHint),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l.homeClose),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$count · ${l.notificationsEnabledTypes}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: c.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 8),
          const SizedBox(height: 12),
          access.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => TextButton.icon(
              onPressed: () => ref.invalidate(notificationAccessProvider),
              icon: const Icon(Icons.refresh),
              label: Text(l.homeRetry),
            ),
            data: (value) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l.notificationsPermission}: ${value.allowed == true
                      ? l.notificationsAllowed
                      : value.allowed == false
                      ? l.notificationsBlocked
                      : l.notificationsUnknown}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: c.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${NumberFormat.decimalPattern(l.localeName).format(value.pendingCount)} · ${l.notificationsPending}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: c.onPrimaryContainer,
                  ),
                ),
                if (value.allowed == false) ...[
                  const SizedBox(height: 12),
                  Text(
                    l.notificationsPermissionHint,
                    style: TextStyle(color: c.onPrimaryContainer),
                  ),
                  TextButton(
                    onPressed: () =>
                        changeNotification(context, ref, 'access', () async {
                          await ref
                              .read(notificationAccessServiceProvider)
                              .request();
                          final status = await ref
                              .read(notificationAccessServiceProvider)
                              .read();
                          if (!status.blocked && status.allowed == true) {
                            await ref
                                .read(notificationCommandsProvider.notifier)
                                .sync();
                          }
                        }),
                    child: Text(l.notificationsGrant),
                  ),
                ],
                if (value.exactAlarms == false) ...[
                  const SizedBox(height: 12),
                  Text(
                    l.notificationsExactHint,
                    style: TextStyle(color: c.onPrimaryContainer),
                  ),
                  TextButton(
                    onPressed: () => changeNotification(
                      context,
                      ref,
                      'access',
                      ref
                          .read(notificationAccessServiceProvider)
                          .requestExactAlarms,
                    ),
                    child: Text(l.notificationsExact),
                  ),
                ],
                TextButton.icon(
                  onPressed: () => ref
                      .read(notificationAccessServiceProvider)
                      .openSettings(),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(l.notificationsSystemSettings),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PrayerNotificationControls extends ConsumerWidget {
  const PrayerNotificationControls({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final values = ref.watch(
      appSettingsProvider.select(
        (s) => (
          s.prayerNotificationsEnabled,
          s.fajrNotificationEnabled,
          s.sunriseNotificationEnabled,
          s.dhuhrNotificationEnabled,
          s.asrNotificationEnabled,
          s.maghribNotificationEnabled,
          s.ishaNotificationEnabled,
        ),
      ),
    );
    final notifier = ref.read(appSettingsProvider.notifier);
    final busy = ref.watch(
      notificationCommandsProvider.select((s) => s.busy.contains('prayers')),
    );
    final flags = [
      values.$2,
      values.$3,
      values.$4,
      values.$5,
      values.$6,
      values.$7,
    ];
    final toggles = [
      notifier.toggleFajrNotification,
      notifier.toggleSunriseNotification,
      notifier.toggleDhuhrNotification,
      notifier.toggleAsrNotification,
      notifier.toggleMaghribNotification,
      notifier.toggleIshaNotification,
    ];
    return NotificationGroup(
      title: l.notificationsPrayer,
      icon: Icons.mosque_outlined,
      children: [
        NotificationControl(
          title: l.notificationsPrayerMaster,
          subtitle: l.notificationsPrayerHint,
          icon: Icons.notifications_active_outlined,
          value: values.$1,
          onChanged: busy
              ? null
              : (_) => changeNotification(
                  context,
                  ref,
                  'prayers',
                  notifier.togglePrayerNotifications,
                ),
        ),
        const Divider(),
        if (values.$1) ...[
          for (final (index, key) in prayerKeys.indexed)
            NotificationControl(
              title: prayerLabel(l, key),
              icon: index == 1
                  ? Icons.wb_sunny_outlined
                  : Icons.mosque_outlined,
              value: flags[index],
              onChanged: busy
                  ? null
                  : (_) => changeNotification(
                      context,
                      ref,
                      'prayers',
                      toggles[index],
                    ),
            ),
          const Divider(),
          NotificationControl(
            title: l.notificationsSounds,
            icon: Icons.record_voice_over_outlined,
            onTap: () async {
              await showDialog<void>(
                context: context,
                builder: (_) => const AdhanSettingsDialog(),
              );
              ref.invalidate(notificationAccessProvider);
            },
          ),
        ] else
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l.notificationsPrayerOffHint),
          ),
        if (Platform.isAndroid)
          NotificationControl(
            title: l.notificationsSoundChannels,
            subtitle: l.notificationsSoundsHint,
            icon: Icons.volume_up_outlined,
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => const NotificationSoundSettingsDialog(),
            ),
          ),
      ],
    );
  }
}

enum DailyReminderKind { morning, evening, quran }

class DailyReminderControl extends ConsumerWidget {
  const DailyReminderControl({super.key, required this.kind});
  final DailyReminderKind kind;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final quran = kind == DailyReminderKind.quran;
    final morning = kind == DailyReminderKind.morning;
    final data = quran
        ? ref.watch(
            quranSettingsProvider.select(
              (s) => (s.isDailyReminderEnabled, s.dailyReminderTime),
            ),
          )
        : ref.watch(
            appSettingsProvider.select(
              (s) => morning
                  ? (s.morningAdkarReminder, s.morningAdkarTime)
                  : (s.eveningAdkarReminder, s.eveningAdkarTime),
            ),
          );
    final (enabled, time) = data;
    final key = kind.name;
    final busy = ref.watch(
      notificationCommandsProvider.select((s) => s.busy.contains(key)),
    );
    final app = ref.read(appSettingsProvider.notifier);
    final q = ref.read(quranSettingsProvider.notifier);
    final toggle = quran
        ? q.toggleDailyReminder
        : morning
        ? app.toggleMorningAdkarReminder
        : app.toggleEveningAdkarReminder;
    final setTime = quran
        ? q.setDailyReminderTime
        : morning
        ? app.setMorningAdkarTime
        : app.setEveningAdkarTime;
    final automatic = quran
        ? l.notificationsAfterFajr
        : morning
        ? l.notificationsAtFajr
        : l.notificationsAtMaghrib;
    final use24 = ref.watch(
      appSettingsProvider.select((s) => s.use24HourFormat),
    );
    final parsed = DateTime.tryParse('2000-01-01 ${time ?? ''}:00');
    final label = parsed == null
        ? automatic
        : (use24 ? DateFormat.Hm(l.localeName) : DateFormat.jm(l.localeName))
              .format(parsed);
    return NotificationControl(
      title: quran
          ? l.notificationsQuran
          : morning
          ? l.notificationsMorning
          : l.notificationsEvening,
      subtitle: enabled ? l.notificationsEveryDay : l.notificationsOff,
      icon: quran
          ? Icons.menu_book_outlined
          : morning
          ? Icons.wb_sunny_outlined
          : Icons.nightlight_outlined,
      value: enabled,
      onChanged: busy
          ? null
          : (_) => changeNotification(context, ref, key, toggle),
      footer: enabled
          ? Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton.icon(
                  onPressed: busy
                      ? null
                      : () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: parsed == null
                                ? const TimeOfDay(hour: 8, minute: 0)
                                : TimeOfDay.fromDateTime(parsed),
                            helpText: l.notificationsTime,
                            builder: (context, child) => MediaQuery(
                              data: MediaQuery.of(
                                context,
                              ).copyWith(alwaysUse24HourFormat: use24),
                              child: child!,
                            ),
                          );
                          if (picked != null && context.mounted) {
                            await changeNotification(
                              context,
                              ref,
                              key,
                              () => setTime(
                                '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}',
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.schedule_outlined, size: 18),
                  label: Text(label),
                ),
                if (time != null)
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => changeNotification(
                            context,
                            ref,
                            key,
                            () => setTime(null),
                          ),
                    child: Text(l.notificationsAutomatic),
                  ),
              ],
            )
          : null,
    );
  }
}

class SeasonalNotificationControls extends ConsumerWidget {
  const SeasonalNotificationControls({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(ramadanNotificationCoordinatorProvider);
    if (!ref.watch(ramadanFeaturesProvider).enabled) {
      return const SizedBox.shrink();
    }
    ref.watch(ramadanReminderSettingsProvider);
    final l = AppLocalizations.of(context)!;
    final prefs = sl<SharedPreferences>();
    final busy = ref.watch(
      notificationCommandsProvider.select((s) => s.busy.contains('seasonal')),
    );
    return NotificationGroup(
      title: l.notificationsSeasonal,
      icon: Icons.nights_stay_outlined,
      children: [
        for (final (key, title) in [
          ('ramadan_suhoor', l.ramadanSuhoor),
          ('ramadan_reading', l.ramadanReadingReminder),
        ])
          NotificationControl(
            title: title,
            icon: key == 'ramadan_suhoor'
                ? Icons.wb_twilight_rounded
                : Icons.menu_book_outlined,
            value: prefs.getBool(key) ?? false,
            onChanged: busy
                ? null
                : (value) => changeNotification(
                    context,
                    ref,
                    'seasonal',
                    () async {
                      if (ref.read(ramadanFeaturesProvider).enabled) {
                        await ref
                            .read(ramadanReminderSettingsProvider.notifier)
                            .set(key, value);
                        ref.invalidate(ramadanNotificationCoordinatorProvider);
                        ref.read(ramadanNotificationCoordinatorProvider);
                        await ref.read(ramadanSchedulerProvider).settled;
                      }
                    },
                  ),
          ),
        NotificationControl(
          title: l.ramadanReminders,
          subtitle: l.notificationsSeasonalHint,
          icon: Icons.tune_rounded,
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RamadanRemindersPage()),
            );
            if (context.mounted) {
              await ref.read(ramadanSchedulerProvider).settled;
              ref.invalidate(notificationAccessProvider);
            }
          },
        ),
      ],
    );
  }
}
