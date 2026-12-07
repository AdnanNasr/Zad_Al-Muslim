import '../../core/common/providers/home_clock_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/di/injection_container.dart';
import '../../domain/entities/prayer_time.dart';
import '../../domain/repositories/i_prayer_repository.dart';
import '../../infrastructure/models/prayer_time_entity.dart';
import '../pray_time/presentation/providers/prayer_adjustments_provider.dart';
import 'ramadan_model.dart';

final prayerDatabaseChangesProvider = StreamProvider<int>((ref) async* {
  var revision = 0;
  await for (final _ in sl<Isar>().prayerTimeEntitys.watchLazy(
    fireImmediately: true,
  )) {
    yield revision++;
  }
});
final ramadanCalendarDayProvider = Provider<DateTime>(
  (ref) => localDay(ref.watch(homeClockProvider).value ?? DateTime.now()),
);
final ramadanDaysProvider = FutureProvider<List<RamadanDay>>((ref) async {
  ref.watch(prayerDatabaseChangesProvider);
  final adjustmentState = ref.watch(prayerAdjustmentsProvider);
  final adjustments = adjustmentState.value;
  if (adjustments == null) return [];
  final repository = sl<IPrayerRepository>();
  final now = ref.watch(ramadanCalendarDayProvider);
  return Future.wait(
    List.generate(30, (index) async {
      final date = DateTime(now.year, now.month, now.day + index);
      final prayers = await repository.getPrayersForDay(date);
      DateTime? time(PrayerName name, int offset) {
        final matches = prayers.where((p) => p.prayerName == name);
        if (matches.isEmpty) return null;
        return matches.first.time.toLocal().add(Duration(minutes: offset));
      }

      return RamadanDay(
        date,
        time(PrayerName.fajr, adjustments.fajrOffset),
        time(PrayerName.maghrib, adjustments.maghribOffset),
      );
    }),
  );
});
final readingPlanProvider = NotifierProvider<ReadingPlanNotifier, ReadingPlan?>(
  ReadingPlanNotifier.new,
);

class ReadingPlanNotifier extends Notifier<ReadingPlan?> {
  static const key = 'ramadan_reading_plan_v1';
  @override
  ReadingPlan? build() =>
      ReadingPlan.decode(sl<SharedPreferences>().getString(key));
  Future<void> save(ReadingPlan plan) async {
    if (!await sl<SharedPreferences>().setString(key, plan.encode())) {
      throw StateError('Plan storage failed');
    }
    state = plan;
  }
}

final ramadanReminderSettingsProvider =
    NotifierProvider<RamadanReminderSettings, int>(RamadanReminderSettings.new);

class RamadanReminderSettings extends Notifier<int> {
  @override
  int build() => 0;
  Future<void> set(String key, Object value) async {
    final prefs = sl<SharedPreferences>();
    final success = value is bool
        ? await prefs.setBool(key, value)
        : await prefs.setInt(key, value as int);
    if (!success) throw StateError('Reminder storage failed');
    state++;
  }
}
