import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import '../../domain/entities/prayer_times_entity.dart';
import '../providers/next_prayer_provider.dart';
import '../providers/prayer_timeline_provider.dart';

String prayerLabel(AppLocalizations l, String key) => switch (key) {
  'الفجر' => l.fajer,
  'الشروق' => l.prayerSunrise,
  'الظهر' => l.duhur,
  'العصر' => l.asr,
  'المغرب' => l.magrib,
  'العشاء' => l.esha,
  _ => key,
};
const prayerIcons = [
  Icons.wb_twilight_rounded,
  Icons.wb_sunny_outlined,
  Icons.wb_sunny_rounded,
  Icons.cloud_outlined,
  Icons.nightlight_round,
  Icons.bedtime_outlined,
];
String prayerTime(DateTime time, bool use24, String locale) =>
    (use24 ? DateFormat.Hm(locale) : DateFormat.jm(locale)).format(time);

class PrayerDateHeading extends StatelessWidget {
  const PrayerDateHeading({
    super.key,
    required this.date,
    required this.today,
    required this.onPrevious,
    required this.onNext,
    required this.onPick,
    required this.onToday,
  });
  final DateTime date;
  final bool today;
  final VoidCallback? onPrevious, onNext;
  final VoidCallback onPick, onToday;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hijri = HijriCalendar.fromDate(date);
    final number = NumberFormat('0', l.localeName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l.prayerPrevious,
              onPressed: onPrevious,
              icon: const BackButtonIcon(),
            ),
            Expanded(
              child: TextButton(
                onPressed: onPick,
                child: Text(
                  DateFormat.yMMMMEEEEd(l.localeName).format(date),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            IconButton(
              tooltip: l.prayerNextDay,
              onPressed: onNext,
              icon: const RotatedBox(quarterTurns: 2, child: BackButtonIcon()),
            ),
          ],
        ),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${l.homeHijri} · ${number.format(hijri.hDay)} / ${number.format(hijri.hMonth)} / ${number.format(hijri.hYear)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (!today)
              TextButton.icon(
                onPressed: onToday,
                icon: const Icon(Icons.today_outlined, size: 18),
                label: Text(l.homeToday),
              ),
          ],
        ),
      ],
    );
  }
}

/// The second-by-second subscription is confined to this section.
class PrayerHero extends ConsumerWidget {
  const PrayerHero({super.key, required this.use24});
  final bool use24;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // The artwork stays blue in both themes, so use a fixed contrasting palette.
    const navy = Color(0xFF102E46);
    const cream = Color(0xFFFFF3CE);
    const secondary = Color(0xFFE0EDF5);
    final interval = ref.watch(prayerIntervalProvider);
    final now = ref.watch(prayerClockProvider).value ?? DateTime.now();
    final entry = interval.value;
    final remaining = entry?.remaining(now) ?? Duration.zero;
    final number = NumberFormat('00', l.localeName);
    final countdown =
        '${number.format(remaining.inHours)}:${number.format(remaining.inMinutes.remainder(60))}:${number.format(remaining.inSeconds.remainder(60))}';
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage("assets/images/home/prayer_times_background.jpg"),
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
        color: navy,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xB3102E46), Color(0xE6102E46)],
          ),
        ),
        child: interval.isLoading
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.homePrayerLoading,
                    style: const TextStyle(color: secondary),
                  ),
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(
                    color: cream,
                    backgroundColor: Color(0x33FFFFFF),
                  ),
                ],
              )
            : entry == null
            ? Text(
                l.prayerTomorrowUnavailable,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.homeNextPrayer,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: secondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 18,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        prayerLabel(l, entry.key),
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        prayerTime(entry.next, use24, l.localeName),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: cream,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (entry.next.day != now.day)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: cream,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            l.prayerTomorrow,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l.homeRemaining,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: secondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Do not announce every tick to screen readers.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      countdown,
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.displayMedium?.copyWith(
                        color: cream,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (entry.progress(now) case final double progress) ...[
                    const SizedBox(height: 18),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(8),
                      color: cream,
                      backgroundColor: Colors.white.withValues(alpha: .2),
                      semanticsLabel: l.prayerInterval,
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class PrayerSchedule extends ConsumerWidget {
  const PrayerSchedule({
    super.key,
    required this.entity,
    required this.currentDay,
    required this.use24,
    required this.enabled,
    required this.offsets,
    required this.onNotification,
    required this.onAdjust,
  });
  final PrayerTimesEntity entity;
  final bool currentDay, use24;
  final List<bool> enabled;
  final List<int> offsets;
  final VoidCallback onNotification;
  final void Function(String key, int offset) onAdjust;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rebuild only when the upcoming prayer changes, not on each tick.
    final next = currentDay
        ? ref.watch(prayerIntervalProvider.select((value) => value.value?.next))
        : null;
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final sunrisePassed =
        currentDay &&
        ref.watch(
          prayerClockProvider.select(
            (value) =>
                !(value.value ?? DateTime.now()).isBefore(entity.sunrise),
          ),
        );
    final moments = prayerMoments(entity);
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: c.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final (index, time) in moments.indexed)
              Builder(
                builder: (context) {
                  final active = currentDay && index != 1 && time == next;
                  final passed =
                      currentDay &&
                      (index == 1
                          ? sunrisePassed
                          : !time.isAfter(DateTime.now()));
                  final foreground = active
                      ? c.onPrimaryContainer
                      : c.onSurface;
                  final name = prayerLabel(l, prayerKeys[index]);
                  return Container(
                    decoration: BoxDecoration(
                      color: active ? c.primaryContainer : null,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      12,
                      12,
                      4,
                      12,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final large =
                            constraints.maxWidth < 350 ||
                            MediaQuery.textScalerOf(context).scale(14) > 21;
                        final label = Row(
                          children: [
                            Icon(
                              passed
                                  ? Icons.check_circle_outline
                                  : prayerIcons[index],
                              size: 22,
                              color: active ? foreground : c.onSurfaceVariant,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: foreground,
                                          fontWeight: active
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                        ),
                                  ),
                                  if (index == 1 || active || currentDay)
                                    Text(
                                      index == 1
                                          ? l.prayerSunriseHint
                                          : active
                                          ? l.homeNextPrayer
                                          : passed
                                          ? l.prayerPassed
                                          : l.prayerUpcoming,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: active
                                                ? foreground
                                                : c.onSurfaceVariant,
                                          ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        );
                        final details = Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                prayerTime(time, use24, l.localeName),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: foreground,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: enabled[index]
                                  ? l.prayerNotificationsOn
                                  : l.prayerNotificationsOff,
                              onPressed: onNotification,
                              icon: Icon(
                                enabled[index]
                                    ? Icons.notifications_active_outlined
                                    : Icons.notifications_off_outlined,
                                color: active ? foreground : c.onSurfaceVariant,
                                size: 20,
                              ),
                            ),
                            IconButton(
                              tooltip:
                                  '${l.prayerAdjust} · $name${offsets[index] == 0 ? '' : ' (${offsets[index]})'}',
                              onPressed: () =>
                                  onAdjust(prayerKeys[index], offsets[index]),
                              icon: Icon(
                                offsets[index] == 0
                                    ? Icons.tune_rounded
                                    : Icons.edit_outlined,
                                size: 20,
                                color: offsets[index] == 0
                                    ? c.onSurfaceVariant
                                    : c.secondary,
                              ),
                            ),
                          ],
                        );
                        return large
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  label,
                                  const SizedBox(height: 8),
                                  details,
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(child: label),
                                  const SizedBox(width: 12),
                                  Flexible(child: details),
                                ],
                              );
                      },
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
