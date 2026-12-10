import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/prayer_times_entity.dart';
import 'next_prayer_provider.dart';
import 'pray_times_provider.dart';

// Dataset keys also used by the existing adjustment and notification services.
const prayerKeys = ['الفجر', 'الشروق', 'الظهر', 'العصر', 'المغرب', 'العشاء'];

List<DateTime> prayerMoments(PrayerTimesEntity day) => [
  day.fajr,
  day.sunrise,
  day.dhuhr,
  day.asr,
  day.maghrib,
  day.isha,
];

class PrayerInterval {
  const PrayerInterval({required this.key, required this.next, this.previous});
  final String key;
  final DateTime next;
  final DateTime? previous;
  Duration remaining(DateTime now) =>
      next.isAfter(now) ? next.difference(now) : Duration.zero;
  double? progress(DateTime now) {
    final start = previous;
    if (start == null || !next.isAfter(start)) return null;
    return (now.difference(start).inMilliseconds /
            next.difference(start).inMilliseconds)
        .clamp(0, 1);
  }
}

/// Sunrise is deliberately excluded. Adjacent days use actual repository times,
/// so calendar and daylight-saving transitions never assume a 24-hour day.
PrayerInterval? resolvePrayerInterval({
  required DateTime now,
  required PrayerTimesEntity today,
  PrayerTimesEntity? yesterday,
  PrayerTimesEntity? tomorrow,
}) {
  final entries = <({String key, DateTime time})>[
    for (final day in [yesterday, today, tomorrow])
      if (day != null)
        for (final (index, time) in prayerMoments(day).indexed)
          if (index != 1) (key: prayerKeys[index], time: time),
  ]..sort((a, b) => a.time.compareTo(b.time));
  DateTime? previous;
  for (final entry in entries) {
    if (entry.time.isAfter(now)) {
      return PrayerInterval(
        key: entry.key,
        next: entry.time,
        previous: previous,
      );
    }
    previous = entry.time;
  }
  return null;
}

final prayerIntervalProvider = Provider<AsyncValue<PrayerInterval?>>((ref) {
  final now = ref.watch(prayerClockProvider).value ?? DateTime.now();
  final date = DateTime(now.year, now.month, now.day);
  final today = ref.watch(prayerTimesForDayProvider(date));
  final yesterday = ref.watch(
    prayerTimesForDayProvider(DateTime(date.year, date.month, date.day - 1)),
  );
  final tomorrow = ref.watch(
    prayerTimesForDayProvider(DateTime(date.year, date.month, date.day + 1)),
  );
  return today.whenData(
    (day) => day == null
        ? null
        : resolvePrayerInterval(
            now: now,
            today: day,
            yesterday: yesterday.value,
            tomorrow: tomorrow.value,
          ),
  );
});
