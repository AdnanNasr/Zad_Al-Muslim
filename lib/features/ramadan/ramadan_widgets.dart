import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../pray_time/presentation/providers/next_prayer_provider.dart';
import '../pray_time/presentation/providers/user_address_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/di/injection_container.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/common/providers/home_clock_provider.dart';
import '../../core/utils/notifications/notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../adkar/presentation/providers/adkar_provider.dart';
import '../adkar/presentation/pages/adkar_details_page.dart';
import '../quran/presentation/pages/quran_pages.dart';
import 'ramadan_config.dart';
import 'ramadan_model.dart';
import 'ramadan_providers.dart';
import 'ramadan_notifications.dart';

class RamadanRuntime extends ConsumerStatefulWidget {
  const RamadanRuntime({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<RamadanRuntime> createState() => _RamadanRuntimeState();
}

class _RamadanRuntimeState extends ConsumerState<RamadanRuntime>
    with WidgetsBindingObserver {
  Timer? _timer;
  DateTime _day = localDay(DateTime.now());
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(minutes: 15), (_) => _refresh());
    Future.microtask(_refresh);
  }

  void _refresh() {
    if (!mounted) return;
    final day = localDay(DateTime.now());
    if (_day != day) {
      _day = day;
      ref.invalidate(ramadanDaysProvider);
    }
    unawaited(ref.read(ramadanFeaturesProvider.notifier).refresh());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(ramadanDaysProvider);
      _refresh();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(ramadanNotificationCoordinatorProvider);
    return widget.child;
  }
}

class RamadanGuard extends ConsumerWidget {
  const RamadanGuard({super.key, required this.child, this.lastTen = false});
  final Widget child;
  final bool lastTen;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(ramadanFeaturesProvider);
    return (lastTen ? flags.lastTenEnabled : flags.enabled)
        ? child
        : Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(AppLocalizations.of(context)!.ramadanDisabled),
            ),
          );
  }
}

class RamadanTodayCard extends ConsumerWidget {
  const RamadanTodayCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(ramadanFeaturesProvider).enabled) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context)!;
    final now = ref.watch(prayerClockProvider).value ?? DateTime.now();
    final dayState = ref.watch(ramadanDaysProvider);
    final days = dayState.isLoading || dayState.hasError
        ? null
        : dayState.value;
    final today = days
        ?.where((d) => localDay(d.date) == localDay(now))
        .firstOrNull;
    final tomorrowDate = DateTime(now.year, now.month, now.day + 1);
    final tomorrow = days
        ?.where((d) => localDay(d.date) == tomorrowDate)
        .firstOrNull;
    final target = today == null ? null : ramadanTarget(now, today, tomorrow);
    final before = today?.maghrib != null && now.isBefore(today!.maghrib!);
    final remaining = target?.difference(now);
    final adkar = ref
        .watch(allAdkarProvider)
        .value
        ?.where((a) => a.category == 'أذكار الصباح والمساء')
        .firstOrNull;
    return Card(
      margin: const EdgeInsets.all(14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.ramadanToday, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              target == null || remaining == null || remaining.isNegative
                  ? l.ramadanUnavailable
                  : '${before ? l.ramadanMaghrib : l.ramadanFajr}: ${DateFormat.Hm(l.localeName).format(target)}',
            ),
            if (before && remaining != null && !remaining.isNegative)
              Text(
                '${remaining.inHours.toString().padLeft(2, '0')}:${remaining.inMinutes.remainder(60).toString().padLeft(2, '0')}:${remaining.inSeconds.remainder(60).toString().padLeft(2, '0')}',
                textDirection: TextDirection.ltr,
              ),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/ramadan/plan'),
                  child: Text(l.ramadanContinue),
                ),
                TextButton(
                  onPressed: adkar == null
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RamadanGuard(
                              child: AdkarDetailsPage(adkarEntity: adkar),
                            ),
                          ),
                        ),
                  child: Text(l.ramadanEvening),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/ramadan'),
                  child: Text(l.ramadanToday),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class RamadanHomePage extends ConsumerWidget {
  const RamadanHomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.ramadanToday)),
      body: ListView(
        children: [
          const RamadanTodayCard(),
          for (final entry in [
            (l.ramadanPlan, '/ramadan/plan'),
            (l.ramadanReminders, '/ramadan/reminders'),
            (l.ramadanTimetable, '/ramadan/timetable'),
            if (ref.watch(ramadanFeaturesProvider).lastTenEnabled)
              (l.ramadanLastTen, '/ramadan/last-ten'),
          ])
            ListTile(
              title: Text(entry.$1),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, entry.$2),
            ),
        ],
      ),
    );
  }
}

class ReadingPlanPage extends ConsumerStatefulWidget {
  const ReadingPlanPage({super.key});
  @override
  ConsumerState<ReadingPlanPage> createState() => _ReadingPlanPageState();
}

class _ReadingPlanPageState extends ConsumerState<ReadingPlanPage> {
  final _start = TextEditingController(text: '1');
  final _days = TextEditingController(text: '30');
  final _through = TextEditingController();
  bool _busy = false;
  @override
  void dispose() {
    _start.dispose();
    _days.dispose();
    _through.dispose();
    super.dispose();
  }

  Future<void> _save(ReadingPlan Function() action) async {
    setState(() => _busy = true);
    try {
      await ref.read(readingPlanProvider.notifier).save(action());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.ramadanInvalid)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final plan = ref.watch(readingPlanProvider);
    final now = ref.watch(homeClockProvider).value ?? DateTime.now();
    return Scaffold(
      appBar: AppBar(title: Text(l.ramadanPlan)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (plan != null) ...[
            Text(
              plan.complete
                  ? l.ramadanDone
                  : plan.dailyPages(now) == 0
                  ? l.ramadanDayDone
                  : l.ramadanPortion(plan.nextPage, plan.target(now)),
            ),
            if (!plan.complete) ...[
              FilledButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RamadanGuard(
                      child: QuranPages(pageNumber: plan.nextPage),
                    ),
                  ),
                ),
                child: Text(l.ramadanContinue),
              ),
              TextField(
                controller: _through,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l.ramadanRecord,
                  hintText: '${plan.target(now)}',
                ),
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => _save(
                        () => plan.recordThrough(int.parse(_through.text), now),
                      ),
                child: Text(l.ramadanRecord),
              ),
              Text(l.ramadanRebalance),
            ],
            for (final portion in plan.schedule(now))
              ListTile(
                title: Text(DateFormat.yMMMd(l.localeName).format(portion.$1)),
                subtitle: Text(l.ramadanPages(portion.$2, portion.$3)),
              ),
            const Divider(),
          ],
          TextField(
            controller: _start,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.ramadanStart),
          ),
          TextField(
            controller: _days,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.ramadanDuration),
          ),
          FilledButton(
            onPressed: _busy
                ? null
                : () => _save(
                    () => ReadingPlan.create(
                      int.parse(_start.text),
                      int.parse(_days.text),
                      now,
                    ),
                  ),
            child: Text(l.ramadanSave),
          ),
          if (plan != null && !plan.complete)
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _save(
                      () => plan.redistribute(now, int.parse(_days.text)),
                    ),
              child: Text(l.ramadanRebalance),
            ),
        ],
      ),
    );
  }
}

class RamadanRemindersPage extends ConsumerWidget {
  const RamadanRemindersPage({super.key});
  Future<void> _toggle(WidgetRef ref, String key, bool enabled) async {
    if (enabled) {
      await NotificationService.plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await NotificationService.plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
    await ref.read(ramadanReminderSettingsProvider.notifier).set(key, enabled);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(ramadanReminderSettingsProvider);
    final l = AppLocalizations.of(context)!;
    final prefs = sl<SharedPreferences>();
    final minute = prefs.getInt('ramadan_reading_minute') ?? 1200;
    return Scaffold(
      appBar: AppBar(title: Text(l.ramadanReminders)),
      body: ListView(
        children: [
          SwitchListTile(
            title: Text(l.ramadanSuhoor),
            value: prefs.getBool('ramadan_suhoor') ?? false,
            onChanged: (v) => _toggle(ref, 'ramadan_suhoor', v),
          ),
          ListTile(
            title: Text(l.ramadanLead),
            trailing: DropdownButton<int>(
              value: prefs.getInt('ramadan_suhoor_minutes') ?? 45,
              items: [15, 30, 45, 60, 90, 120]
                  .map((n) => DropdownMenuItem(value: n, child: Text('$n')))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  ref
                      .read(ramadanReminderSettingsProvider.notifier)
                      .set('ramadan_suhoor_minutes', v);
                }
              },
            ),
          ),
          SwitchListTile(
            title: Text(l.ramadanReadingReminder),
            value: prefs.getBool('ramadan_reading') ?? false,
            onChanged: (v) => _toggle(ref, 'ramadan_reading', v),
          ),
          ListTile(
            title: Text(l.ramadanReadingReminder),
            subtitle: Text(
              TimeOfDay(
                hour: minute ~/ 60,
                minute: minute % 60,
              ).format(context),
            ),
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
              );
              if (time != null) {
                await ref
                    .read(ramadanReminderSettingsProvider.notifier)
                    .set(
                      'ramadan_reading_minute',
                      time.hour * 60 + time.minute,
                    );
              }
            },
          ),
          if (ref.watch(ramadanDaysProvider).value?.firstOrNull?.fajr == null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l.ramadanUnavailable),
            ),
        ],
      ),
    );
  }
}

class RamadanTimetablePage extends ConsumerWidget {
  const RamadanTimetablePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final now = ref.watch(homeClockProvider).value ?? DateTime.now();
    return Scaffold(
      appBar: AppBar(title: Text(l.ramadanTimetable)),
      body: ref
          .watch(ramadanDaysProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(child: Text(l.ramadanUnavailable)),
            data: (days) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(ref.watch(userAddressProvider).value?.locality ?? ''),
                Text(l.ramadanDates),
                const SizedBox(height: 12),
                for (final day in days)
                  Card(
                    color: localDay(day.date) == localDay(now)
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    child: ListTile(
                      title: Text(
                        DateFormat.yMMMd(l.localeName).format(day.date),
                      ),
                      subtitle: Text(
                        '${l.ramadanFajrLabel}: ${day.fajr == null ? '—' : DateFormat.Hm(l.localeName).format(day.fajr!)}    ${l.ramadanMaghribLabel}: ${day.maghrib == null ? '—' : DateFormat.Hm(l.localeName).format(day.maghrib!)}',
                      ),
                    ),
                  ),
              ],
            ),
          ),
    );
  }
}

final ramadanContentProvider = FutureProvider<List<(String, String)>>((
  ref,
) async {
  final hisn =
      jsonDecode(await rootBundle.loadString('assets/json/hisn_almuslim.json'))
          as Map<String, dynamic>;
  final entries = <(String, String)>[];
  // These categories have a one-to-one text/source mapping in the bundled asset.
  for (final category in [
    'دعاء قنوت الوتر',
    'الذكر عقب السلام من الوتر',
    'الاستغفار والتوبة',
    'دعاء السجود',
  ]) {
    final content = hisn[category] as Map<String, dynamic>;
    final texts = content['text'] as List;
    final notes = content['footnote'] as List;
    if (texts.length != notes.length) continue;
    for (var i = 0; i < texts.length; i++) {
      if ((notes[i] as String).trim().isNotEmpty) {
        entries.add((texts[i] as String, notes[i] as String));
      }
    }
  }
  final bukhari =
      jsonDecode(await rootBundle.loadString('assets/json/ar_bukhari.json'))
          as Map<String, dynamic>;
  for (final h in bukhari['hadiths'] as List) {
    if ([2014, 2017, 2024].contains(h['hadithnumber'])) {
      entries.add((h['text'] as String, 'صحيح البخاري • ${h['hadithnumber']}'));
    }
  }
  return entries;
});

class RamadanLastTenPage extends ConsumerWidget {
  const RamadanLastTenPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.ramadanLastTen)),
      body: ref
          .watch(ramadanContentProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(child: Text(l.ramadanInvalid)),
            data: (items) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l.ramadanContentNote),
                for (final item in items)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SelectableText(
                            item.$1,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 22,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${l.ramadanSource}: ${item.$2}',
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
    );
  }
}
