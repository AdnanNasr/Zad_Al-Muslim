import 'package:flutter_test/flutter_test.dart';
import 'package:zad_al_muslim/features/pray_time/domain/entities/prayer_times_entity.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/prayer_timeline_provider.dart';

PrayerTimesEntity times(int day, {int fajrMinute = 0}) => PrayerTimesEntity(
  date: DateTime(2026, 12, day),
  fajr: DateTime(2026, 12, day, 5, fajrMinute),
  sunrise: DateTime(2026, 12, day, 7),
  dhuhr: DateTime(2026, 12, day, 12),
  asr: DateTime(2026, 12, day, 15),
  maghrib: DateTime(2026, 12, day, 17),
  isha: DateTime(2026, 12, day, 19),
);
void main() {
  final today = times(9);
  test('Sunrise never becomes the next prayer', () {
    for (final hour in [5, 6, 7, 8, 11]) {
      final interval = resolvePrayerInterval(
        now: DateTime(2026, 12, 9, hour),
        today: today,
      )!;
      expect(interval.key, 'الظهر');
      expect(interval.previous, today.fajr);
    }
  });
  test('At the exact prayer boundary the following prayer becomes next', () {
    final before = resolvePrayerInterval(
      now: today.asr.subtract(const Duration(seconds: 1)),
      today: today,
    )!;
    final after = resolvePrayerInterval(now: today.asr, today: today)!;
    expect(before.key, 'العصر');
    expect(
      before.remaining(today.asr.subtract(const Duration(seconds: 1))),
      const Duration(seconds: 1),
    );
    expect(after.key, 'المغرب');
    expect(after.progress(today.asr), 0);
  });
  test('After Isha uses actual next-day Fajr including minute changes', () {
    final tomorrow = times(10, fajrMinute: 4);
    final now = DateTime(2026, 12, 9, 23);
    final result = resolvePrayerInterval(
      now: now,
      today: today,
      tomorrow: tomorrow,
    )!;
    expect(result.key, 'الفجر');
    expect(result.next, tomorrow.fajr);
    expect(result.previous, today.isha);
    expect(result.remaining(now), const Duration(hours: 6, minutes: 4));
    expect(result.progress(now), closeTo(240 / 604, .0001));
  });
  test('Midnight uses yesterday Isha as interval start', () {
    final yesterday = times(8);
    final result = resolvePrayerInterval(
      now: DateTime(2026, 12, 9, 0),
      today: today,
      yesterday: yesterday,
    )!;
    expect(result.previous, yesterday.isha);
    expect(result.next, today.fajr);
    expect(result.progress(DateTime(2026, 12, 9, 0)), .5);
  });
  test('Missing adjacent data never fabricates a prayer time or progress', () {
    expect(
      resolvePrayerInterval(now: DateTime(2026, 12, 9, 23), today: today),
      isNull,
    );
    expect(
      resolvePrayerInterval(
        now: DateTime(2026, 12, 9, 2),
        today: today,
      )!.progress(DateTime(2026, 12, 9, 2)),
      isNull,
    );
  });
  test('Elapsed progress clamps safely after resume and clock changes', () {
    final interval = PrayerInterval(
      key: 'الفجر',
      previous: DateTime.utc(2026, 10, 24, 17),
      next: DateTime.utc(2026, 10, 25, 5, 7),
    );
    expect(interval.progress(DateTime.utc(2026, 10, 24, 16)), 0);
    expect(interval.progress(DateTime.utc(2026, 10, 25, 6)), 1);
    expect(interval.remaining(DateTime.utc(2026, 10, 25, 6)), Duration.zero);
  });
}
