import 'package:zad_al_muslim/core/common/providers/theme_provider.dart';
import 'package:zad_al_muslim/core/extensions/color_ext.dart';

import 'ramadan_components.dart';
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
  const RamadanTodayCard({super.key, this.showExplore = true});
  final bool showExplore;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(ramadanFeaturesProvider).enabled) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context)!;
    final c = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode.isDark;
    final now = ref.watch(prayerClockProvider).value ?? DateTime.now();
    final dayState = ref.watch(ramadanDaysProvider);
    final days = dayState.isLoading || dayState.hasError
        ? null
        : dayState.value;
    final today = days
        ?.where((d) => localDay(d.date) == localDay(now))
        .firstOrNull;
    final tomorrow = days
        ?.where(
          (d) => localDay(d.date) == DateTime(now.year, now.month, now.day + 1),
        )
        .firstOrNull;
    final target = today == null ? null : ramadanTarget(now, today, tomorrow);
    final before = today?.maghrib != null && now.isBefore(today!.maghrib!);
    final remaining = target?.difference(now);
    final valid = target != null && remaining != null && !remaining.isNegative;
    final adkar = ref
        .watch(allAdkarProvider)
        .value
        ?.where((a) => a.category == 'أذكار الصباح والمساء')
        .firstOrNull;
    return Padding(
      padding: showExplore
          ? const EdgeInsets.fromLTRB(14, 8, 14, 8)
          : EdgeInsets.zero,
      child: Container(
        decoration: BoxDecoration(
          gradient: !isDark
              ? LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [c.primaryContainer, c.surface],
                )
              : null,
          color: isDark ? c.surface : null,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: c.primary.withValues(alpha: .16)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.secondaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.nights_stay_rounded,
                      color: c.onSecondaryContainer,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.ramadanToday,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: c.onPrimaryContainer,
                      ),
                    ),
                  ),
                  if (showExplore)
                    IconButton.filledTonal(
                      tooltip: l.ramadanExplore,
                      onPressed: () => Navigator.pushNamed(context, '/ramadan'),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              if (valid) ...[
                Text(
                  '${before ? l.ramadanMaghrib : l.ramadanFajr}: ${DateFormat.Hm(l.localeName).format(target)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: c.onSurface,
                  ),
                ),
                const SizedBox(height: 14),
                if (before)
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      children: [
                        _CountdownCell(
                          value: remaining.inHours,
                          label: l.ramadanHours,
                          themeMode: themeMode,
                        ),
                        const SizedBox(width: 8),
                        _CountdownCell(
                          value: remaining.inMinutes.remainder(60),
                          label: l.ramadanMinutes,
                          themeMode: themeMode,
                        ),
                        const SizedBox(width: 8),
                        _CountdownCell(
                          value: remaining.inSeconds.remainder(60),
                          label: l.ramadanSeconds,
                          themeMode: themeMode,
                        ),
                      ],
                    ),
                  ),
              ] else
                RamadanNotice(text: l.ramadanUnavailable),
              const SizedBox(height: 18),
              RamadanAdaptivePair(
                first: FilledButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/ramadan/plan'),
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: Text(l.ramadanContinue, textAlign: TextAlign.center),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                ),
                second: FilledButton.tonalIcon(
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
                  icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                  label: Text(l.ramadanEvening, textAlign: TextAlign.center),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountdownCell extends StatelessWidget {
  const _CountdownCell({
    required this.value,
    required this.label,
    required this.themeMode,
  });
  final int value;
  final String label;
  final ThemeMode themeMode;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: themeMode.isDark
            ? context.color.primaryContainer
            : context.color.surface.withValues(alpha: .8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value.toString().padLeft(2, '0'),
            style: TextStyle(
              fontSize: 28,
              height: 1.2,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: themeMode.isDark ? context.color.onPrimary : context.color.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: themeMode.isDark ? context.color.onPrimary : context.color.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

class RamadanHomePage extends ConsumerWidget {
  const RamadanHomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return RamadanScaffold(
      title: l.ramadanExplore,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const RamadanTodayCard(showExplore: false),
          const SizedBox(height: 20),
          for (final entry in [
            (
              l.ramadanPlan,
              l.ramadanPlanHint,
              Icons.menu_book_rounded,
              '/ramadan/plan',
            ),
            (
              l.ramadanReminders,
              l.ramadanRemindersHint,
              Icons.notifications_active_outlined,
              '/ramadan/reminders',
            ),
            (
              l.ramadanTimetable,
              l.ramadanTimetableHint,
              Icons.calendar_month_outlined,
              '/ramadan/timetable',
            ),
            if (ref.watch(ramadanFeaturesProvider).lastTenEnabled)
              (
                l.ramadanLastTen,
                l.ramadanLastTenHint,
                Icons.nights_stay_outlined,
                '/ramadan/last-ten',
              ),
          ]) ...[
            RamadanActionCard(
              title: entry.$1,
              subtitle: entry.$2,
              icon: entry.$3,
              gold: entry.$4.endsWith('last-ten'),
              onTap: () => Navigator.pushNamed(context, entry.$4),
            ),
            const SizedBox(height: 12),
          ],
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
  final _start = TextEditingController();
  final _days = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    final plan = ref.read(readingPlanProvider);
    _start.text = '${plan?.nextPage.clamp(1, 604) ?? 1}';
    _days.text = '${plan?.daysLeft(DateTime.now()) ?? 30}';
  }

  @override
  void dispose() {
    _start.dispose();
    _days.dispose();
    super.dispose();
  }

  Future<void> _save(
    ReadingPlan Function() action, {
    bool progress = false,
  }) async {
    final previous = ref.read(readingPlanProvider);
    setState(() => _busy = true);
    try {
      final updated = action();
      await ref.read(readingPlanProvider.notifier).save(updated);
      _start.text = '${updated.nextPage.clamp(1, 604)}';
      _days.text = '${updated.daysLeft(DateTime.now())}';
      if (mounted && progress) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.ramadanProgressSaved),
            action: previous == null
                ? null
                : SnackBarAction(
                    label: AppLocalizations.of(context)!.ramadanUndo,
                    onPressed: () {
                      if (mounted) {
                        _save(() => previous);
                      }
                    },
                  ),
          ),
        );
      }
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

  void _openQuran(ReadingPlan plan) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          RamadanGuard(child: QuranPages(pageNumber: plan.nextPage)),
    ),
  );
  Future<void> _record(ReadingPlan plan, DateTime now) async {
    final page = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _RecordReadingSheet(
        firstPage: plan.nextPage,
        target: plan.target(now).clamp(plan.nextPage, 604),
      ),
    );
    if (page != null && mounted && ref.read(ramadanFeaturesProvider).enabled) {
      await _save(() => plan.recordThrough(page, now), progress: true);
    }
  }

  void _schedule(ReadingPlan plan, DateTime now) {
    final schedule = plan.schedule(now);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => RamadanGuard(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: .65,
          maxChildSize: .9,
          minChildSize: .4,
          builder: (context, controller) {
            final l = AppLocalizations.of(context)!;
            return ListView.separated(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              itemCount: schedule.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: RamadanSectionHeading(
                      title: l.ramadanSchedule,
                      icon: Icons.calendar_month_outlined,
                    ),
                  );
                }
                final portion = schedule[index - 1];
                return RamadanPanel(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat.yMMMd(l.localeName).format(portion.$1),
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.ramadanPages(portion.$2, portion.$3),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _settings(AppLocalizations l, ReadingPlan? plan, DateTime now) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.ramadanPlanIntro,
          style: TextStyle(
            fontSize: 13,
            height: 1.7,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        RamadanAdaptivePair(
          first: _numberField(_start, l.ramadanStart, 604),
          second: _numberField(_days, l.ramadanDuration, 366),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final days in [7, 15, 30])
              ChoiceChip(
                label: Text('$days'),
                selected: _days.text == '$days',
                onSelected: (_) => setState(() => _days.text = '$days'),
              ),
          ],
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _busy
              ? null
              : () {
                  if (_form.currentState!.validate()) {
                    _save(
                      () => ReadingPlan.create(
                        int.parse(_start.text),
                        int.parse(_days.text),
                        now,
                      ),
                    );
                  }
                },
          icon: const Icon(Icons.check_rounded),
          label: Text(l.ramadanSave),
        ),
        if (plan != null && !plan.complete) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () {
                    final days = int.tryParse(_days.text);
                    if (days == null || days < 1 || days > 366) {
                      _form.currentState!.validate();
                      return;
                    }
                    _save(() => plan.redistribute(now, days));
                  },
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(l.ramadanRebalance, textAlign: TextAlign.center),
          ),
        ],
      ],
    ),
  );
  Widget _numberField(
    TextEditingController controller,
    String label,
    int maximum,
  ) => TextFormField(
    key: PageStorageKey('ramadan-number-$maximum'),
    controller: controller,
    keyboardType: TextInputType.number,
    textDirection: TextDirection.ltr,
    decoration: InputDecoration(
      labelText: label,
      alignLabelWithHint: true,
      errorMaxLines: 2,
    ),
    onChanged: (_) => setState(() {}),
    validator: (value) {
      final n = int.tryParse(value ?? '');
      return n == null || n < 1 || n > maximum
          ? AppLocalizations.of(context)!.ramadanInvalid
          : null;
    },
  );
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final c = Theme.of(context).colorScheme;
    final plan = ref.watch(readingPlanProvider);
    final now = ref.watch(homeClockProvider).value ?? DateTime.now();
    return RamadanScaffold(
      title: l.ramadanPlan,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          if (plan == null)
            RamadanPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RamadanSectionHeading(
                    title: l.ramadanNewPlan,
                    icon: Icons.auto_stories_outlined,
                  ),
                  const SizedBox(height: 18),
                  _settings(l, plan, now),
                ],
              ),
            )
          else ...[
            RamadanPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RamadanSectionHeading(
                    title: plan.complete
                        ? l.ramadanDone
                        : plan.dailyPages(now) == 0
                        ? l.ramadanDayDone
                        : l.ramadanTodayLabel,
                    icon: plan.complete || plan.dailyPages(now) == 0
                        ? Icons.task_alt_rounded
                        : Icons.menu_book_rounded,
                  ),
                  const SizedBox(height: 18),
                  if (!plan.complete && plan.dailyPages(now) > 0)
                    Text(
                      l.ramadanPortion(plan.nextPage, plan.target(now)),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: c.primary,
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    l.ramadanReadingPosition,
                    style: TextStyle(fontSize: 12, color: c.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (plan.nextPage - 1) / 604,
                      minHeight: 8,
                      backgroundColor: c.primaryContainer,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(plan.nextPage - 1).clamp(0, 604)} / 604',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 12, color: c.onSurfaceVariant),
                  ),
                  if (!plan.complete) ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _busy ? null : () => _openQuran(plan),
                      icon: const Icon(Icons.menu_book_rounded),
                      label: Text(l.ramadanContinue),
                    ),
                    if (plan.dailyPages(now) > 0) ...[
                      const SizedBox(height: 10),
                      FilledButton.tonalIcon(
                        onPressed: _busy
                            ? null
                            : () => _save(
                                () => plan.recordThrough(plan.target(now), now),
                                progress: true,
                              ),
                        icon: const Icon(Icons.done_rounded),
                        label: Text(l.ramadanMarkDone),
                      ),
                    ],
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: _busy ? null : () => _record(plan, now),
                      child: Text(l.ramadanOtherPages),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            RamadanPanel(
              padding: EdgeInsets.zero,
              child: ExpansionTile(
                key: const PageStorageKey('ramadan-plan-settings'),
                shape: const Border(),
                collapsedShape: const Border(),
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 4,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                leading: Icon(Icons.tune_rounded, color: c.primary),
                title: Text(
                  l.ramadanPlanSettings,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                children: [_settings(l, plan, now)],
              ),
            ),
            if (!plan.complete) ...[
              const SizedBox(height: 12),
              RamadanActionCard(
                title: l.ramadanSchedule,
                subtitle: l.ramadanScheduleHint,
                icon: Icons.calendar_month_outlined,
                onTap: () => _schedule(plan, now),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _RecordReadingSheet extends StatefulWidget {
  const _RecordReadingSheet({required this.firstPage, required this.target});
  final int firstPage, target;
  @override
  State<_RecordReadingSheet> createState() => _RecordReadingSheetState();
}

class _RecordReadingSheetState extends State<_RecordReadingSheet> {
  late final _controller = TextEditingController(text: '${widget.target}');
  final _form = GlobalKey<FormState>();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return RamadanGuard(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RamadanSectionHeading(
                title: l.ramadanOtherPages,
                icon: Icons.bookmark_added_outlined,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _controller,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: l.ramadanRecord),
                validator: (value) {
                  final n = int.tryParse(value ?? '');
                  return n == null || n < widget.firstPage || n > 604
                      ? l.ramadanInvalid
                      : null;
                },
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  if (_form.currentState!.validate()) {
                    Navigator.pop(context, int.parse(_controller.text));
                  }
                },
                child: Text(l.ramadanSaveProgress),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RamadanRemindersPage extends ConsumerWidget {
  const RamadanRemindersPage({super.key});
  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    String key,
    bool enabled,
  ) async {
    try {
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
      await ref
          .read(ramadanReminderSettingsProvider.notifier)
          .set(key, enabled);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.ramadanInvalid)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(ramadanReminderSettingsProvider);
    final l = AppLocalizations.of(context)!;
    final c = Theme.of(context).colorScheme;
    final prefs = sl<SharedPreferences>();
    final minute = prefs.getInt('ramadan_reading_minute') ?? 1200;
    final suhoor = prefs.getBool('ramadan_suhoor') ?? false;
    final reading = prefs.getBool('ramadan_reading') ?? false;
    return RamadanScaffold(
      title: l.ramadanReminders,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          RamadanNotice(text: l.ramadanReminderHint),
          const SizedBox(height: 16),
          RamadanPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: RamadanSectionHeading(
                        title: l.ramadanSuhoor,
                        icon: Icons.wb_twilight_rounded,
                      ),
                    ),
                    Switch(
                      value: suhoor,
                      onChanged: (v) =>
                          _toggle(context, ref, 'ramadan_suhoor', v),
                    ),
                  ],
                ),
                if (suhoor) ...[
                  const SizedBox(height: 18),
                  Text(
                    l.ramadanLead,
                    style: TextStyle(fontSize: 13, color: c.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final n in [15, 30, 45, 60, 90, 120])
                        ChoiceChip(
                          label: Text('$n'),
                          selected:
                              (prefs.getInt('ramadan_suhoor_minutes') ?? 45) ==
                              n,
                          onSelected: (_) => ref
                              .read(ramadanReminderSettingsProvider.notifier)
                              .set('ramadan_suhoor_minutes', n),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          RamadanPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: RamadanSectionHeading(
                        title: l.ramadanReadingReminder,
                        icon: Icons.menu_book_rounded,
                      ),
                    ),
                    Switch(
                      value: reading,
                      onChanged: (v) =>
                          _toggle(context, ref, 'ramadan_reading', v),
                    ),
                  ],
                ),
                if (reading) ...[
                  const SizedBox(height: 18),
                  FilledButton.tonalIcon(
                    onPressed: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: minute ~/ 60,
                          minute: minute % 60,
                        ),
                      );
                      if (time != null &&
                          ref.read(ramadanFeaturesProvider).enabled) {
                        await ref
                            .read(ramadanReminderSettingsProvider.notifier)
                            .set(
                              'ramadan_reading_minute',
                              time.hour * 60 + time.minute,
                            );
                      }
                    },
                    icon: const Icon(Icons.schedule_rounded),
                    label: Text(
                      '${l.ramadanPickTime} • ${TimeOfDay(hour: minute ~/ 60, minute: minute % 60).format(context)}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (ref.watch(ramadanDaysProvider).value?.firstOrNull?.fajr ==
              null) ...[
            const SizedBox(height: 16),
            RamadanNotice(text: l.ramadanUnavailable),
          ],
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
    final c = Theme.of(context).colorScheme;
    final now = ref.watch(homeClockProvider).value ?? DateTime.now();
    final city = ref.watch(userAddressProvider).value?.locality;
    return RamadanScaffold(
      title: l.ramadanTimetable,
      child: ref
          .watch(ramadanDaysProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: RamadanNotice(text: l.ramadanUnavailable),
            ),
            data: (days) => ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: days.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RamadanSectionHeading(
                        title: city?.isNotEmpty == true
                            ? city!
                            : l.ramadanTimetable,
                        icon: Icons.location_on_outlined,
                        subtitle: l.ramadanTimetableHint,
                      ),
                      const SizedBox(height: 14),
                      RamadanNotice(text: l.ramadanDates),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Spacer(flex: 2),
                          Expanded(
                            child: Text(
                              l.ramadanFajrLabel,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              l.ramadanMaghribLabel,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }
                final day = days[index - 1];
                final current = localDay(day.date) == localDay(now);
                return RamadanPanel(
                  color: current ? c.primaryContainer : c.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              current
                                  ? l.ramadanTodayLabel
                                  : DateFormat.EEEE(
                                      l.localeName,
                                    ).format(day.date),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: current
                                    ? c.onPrimaryContainer
                                    : c.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat.MMMd(l.localeName).format(day.date),
                              style: TextStyle(
                                fontSize: 12,
                                color: c.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (final time in [day.fajr, day.maghrib])
                        Expanded(
                          child: Text(
                            time == null
                                ? '—'
                                : DateFormat.Hm(l.localeName).format(time),
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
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
    final c = Theme.of(context).colorScheme;
    return RamadanScaffold(
      title: l.ramadanLastTen,
      child: ref
          .watch(ramadanContentProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: RamadanNotice(text: l.ramadanInvalid),
            ),
            data: (items) => ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: items.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    children: [
                      RamadanSectionHeading(
                        title: l.ramadanLastTen,
                        icon: Icons.nights_stay_outlined,
                        subtitle: l.ramadanLastTenHint,
                      ),
                      const SizedBox(height: 16),
                      RamadanNotice(text: l.ramadanContentNote),
                    ],
                  );
                }
                final item = items[index - 1];
                return RamadanPanel(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: SelectableText(
                          item.$1,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 22,
                            height: 1.9,
                            color: c.onSurface,
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: c.surfaceContainerLow,
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(22),
                          ),
                        ),
                        child: ExpansionTile(
                          shape: const Border(),
                          collapsedShape: const Border(),
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            18,
                            0,
                            18,
                            18,
                          ),
                          leading: Icon(
                            Icons.verified_outlined,
                            size: 18,
                            color: c.secondary,
                          ),
                          title: Text(
                            l.ramadanSource,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: SelectableText(
                                item.$2,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.7,
                                  color: c.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
    );
  }
}
