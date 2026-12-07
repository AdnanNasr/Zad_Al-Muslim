import 'package:flutter_test/flutter_test.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_model.dart';

void main() {
  group('Seasonal flags', () {
    for (final ramadan in [false, true]) {
      for (final lastTen in [false, true]) {
        test('$ramadan / $lastTen', () {
          final features = RamadanFeatures(enabled: ramadan, lastTen: lastTen);
          expect(features.enabled, ramadan);
          expect(features.lastTenEnabled, ramadan && lastTen);
        });
      }
    }
  });
  group('Reading plan', () {
    final now = DateTime(2027, 2, 8);
    test('distributes all remaining pages, including last page', () {
      var plan = ReadingPlan.create(5, 30, now);
      expect(plan.dailyPages(now), 20);
      for (var i = 0; i < 30; i++) {
        final day = DateTime(2027, 2, 8 + i);
        if (!plan.complete) plan = plan.recordThrough(plan.target(day), day);
      }
      expect(plan.nextPage, 605);
      expect(plan.dailyPages(now), 0);
      expect(ReadingPlan.create(604, 30, now).dailyPages(now), 1);
    });
    test('schedule covers remaining pages once and ends within duration', () {
      final plan = ReadingPlan.create(5, 30, now);
      final portions = plan.schedule(now);
      expect(portions.length, 30);
      expect(portions.first.$2, 5);
      expect(portions.last.$3, 604);
      expect(portions.fold<int>(0, (total, p) => total + p.$3 - p.$2 + 1), 600);
      for (var i = 1; i < portions.length; i++) {
        expect(portions[i].$2, portions[i - 1].$3 + 1);
      }
      final doneToday = plan.recordThrough(24, now).schedule(now);
      expect(doneToday.first.$1, DateTime(2027, 2, 9));
      expect(doneToday.first.$2, 25);
    });
    test('missed days recalculate; explicit duration preserves next page', () {
      final plan = ReadingPlan.create(5, 30, now).recordThrough(24, now);
      expect(plan.dailyPages(DateTime(2027, 2, 18)), 29);
      final updated = plan.redistribute(DateTime(2027, 2, 18), 10);
      expect(updated.nextPage, 25);
      expect(updated.dailyPages(DateTime(2027, 2, 18)), 58);
    });
    test('partial reading keeps today’s allocation stable after reload', () {
      var plan = ReadingPlan.create(5, 30, now);
      plan = plan.recordThrough(14, now);
      expect(plan.target(now), 24);
      expect(plan.dailyPages(now), 10);
      plan = ReadingPlan.decode(plan.encode())!;
      expect(plan.target(now), 24);
      plan = plan.recordThrough(24, now);
      expect(plan.dailyPages(now), 0);
      expect(plan.dailyPages(DateTime(2027, 2, 9)), 20);
    });
    test(
      'overdue plan still allocates remaining pages without division by zero',
      () {
        final plan = ReadingPlan.create(600, 1, now);
        expect(plan.dailyPages(DateTime(2027, 3, 10)), 5);
      },
    );
    test('serialization round trip and invalid storage', () {
      final plan = ReadingPlan.create(300, 15, now).recordThrough(320, now);
      final restored = ReadingPlan.decode(plan.encode())!;
      expect(restored.nextPage, 321);
      expect(restored.endDate, plan.endDate);
      for (final invalid in [null, '', '{}', '{"page":0,"end":"2027-01-01"}']) {
        expect(ReadingPlan.decode(invalid), isNull);
      }
    });
    test('rejects invalid input and backwards progress', () {
      expect(() => ReadingPlan.create(0, 30, now), throwsArgumentError);
      expect(() => ReadingPlan.create(605, 30, now), throwsArgumentError);
      expect(() => ReadingPlan.create(1, 0, now), throwsArgumentError);
      expect(() => ReadingPlan.create(1, 367, now), throwsArgumentError);
      expect(
        () => ReadingPlan.create(20, 30, now).recordThrough(19, now),
        throwsArgumentError,
      );
    });
  });
  test('Maghrib boundary uses actual next-day Fajr', () {
    final today = RamadanDay(
      DateTime(2027, 2, 8),
      DateTime(2027, 2, 8, 5),
      DateTime(2027, 2, 8, 18),
    );
    final tomorrow = RamadanDay(
      DateTime(2027, 2, 9),
      DateTime(2027, 2, 9, 4, 57),
      DateTime(2027, 2, 9, 18, 1),
    );
    expect(
      ramadanTarget(DateTime(2027, 2, 8, 17, 59), today, tomorrow),
      today.maghrib,
    );
    expect(
      ramadanTarget(DateTime(2027, 2, 8, 18), today, tomorrow),
      tomorrow.fajr,
    );
    expect(ramadanTarget(DateTime(2027, 2, 8, 18), today, null), isNull);
    expect(ramadanTarget(DateTime(2027, 2, 9, 10), today, tomorrow), isNull);
    expect(
      ramadanTarget(
        DateTime(2027, 2, 8),
        RamadanDay(today.date, null, null),
        tomorrow,
      ),
      isNull,
    );
  });
}
