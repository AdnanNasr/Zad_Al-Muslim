import 'package:zad_al_muslim/features/settings/presentation/widgets/prayer_notification_selection_dialog.dart';
import 'package:zad_al_muslim/features/adhan/services/adhan_settings.dart';
import 'package:zad_al_muslim/core/notification_sound/notification_sound_manager.dart';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/common/pages/notifications_page.dart';
import 'package:zad_al_muslim/core/common/providers/notifications/notification_access_provider.dart';
import 'package:zad_al_muslim/core/common/widgets/notifications/notification_controls.dart';
import 'package:zad_al_muslim/core/common/widgets/notifications/notification_history.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/core/themes/app_theme.dart';
import 'package:zad_al_muslim/core/utils/notifications/notification_inbox_service.dart';
import 'package:zad_al_muslim/domain/repositories/i_notification_scheduler.dart';
import 'package:zad_al_muslim/domain/repositories/i_prayer_repository.dart';
import 'package:zad_al_muslim/domain/usecases/schedule_notifications_usecase.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_config.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_model.dart';

class _Access extends NotificationAccessService {
  NotificationAccess status = const NotificationAccess(
    allowed: false,
    exactAlarms: false,
    pendingCount: 2,
  );
  @override
  Future<NotificationAccess> read() async => status;
}

class _Flags extends RamadanConfig {
  @override
  RamadanFeatures build() =>
      const RamadanFeatures(enabled: true, lastTen: true);
  void disable() {
    state = const RamadanFeatures();
  }
}

class _Repo extends Fake implements IPrayerRepository {}

class _Scheduler extends Fake implements INotificationScheduler {}

class _Schedule extends ScheduleNotificationsUseCase {
  _Schedule() : super(_Repo(), _Scheduler());
  int count = 0;
  bool fail = false;
  @override
  Future<void> call({bool force = false}) async {
    count++;
    if (fail) throw StateError('Scheduling failed');
  }
}

void main() {
  late NotificationInboxService inbox;
  late _Access access;
  late _Schedule schedule;
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'keep_screen_awake_key': false,
      'ramadan_suhoor': true,
    });
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(prefs);
    inbox = NotificationInboxService(prefs);
    sl.registerSingleton<NotificationInboxService>(inbox);
    schedule = _Schedule();
    sl.registerSingleton<ScheduleNotificationsUseCase>(schedule);
    access = _Access();
  });
  tearDown(() async {
    inbox.notifications.dispose();
    await sl.reset();
  });
  Widget wrap(
    Widget child, {
    String language = 'en',
    bool dark = false,
    double scale = 1,
    ProviderContainer? container,
  }) {
    final app = MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: dark ? AppTheme.dark : AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: child,
    );
    return container == null
        ? ProviderScope(
            overrides: [
              notificationAccessServiceProvider.overrideWithValue(access),
            ],
            child: app,
          )
        : UncontrolledProviderScope(container: container, child: app);
  }

  for (final language in ['ar', 'en', 'de']) {
    for (final dark in [false, true]) {
      for (final width in [320.0, 840.0]) {
        testWidgets(
          'Notifications $language dark=$dark width=$width text=200%',
          (tester) async {
            tester.view.physicalSize = Size(width, 900);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              wrap(
                const NotificationsPage(),
                language: language,
                dark: dark,
                scale: 2,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            for (var i = 0; i < 12; i++) {
              await tester.drag(
                find.byType(Scrollable).first,
                const Offset(0, -450),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
            }
          },
        );
      }
    }
  }
  testWidgets('Prayer master switch saves shared setting and schedules once', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const NotificationsPage()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(PrayerNotificationControls),
      350,
    );
    final switchFinder = find
        .descendant(
          of: find.byType(PrayerNotificationControls),
          matching: find.byType(Switch),
        )
        .first;
    await tester.ensureVisible(switchFinder);
    await tester.pumpAndSettle();
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(
      sl<SharedPreferences>().getBool('prayer_notifications_enabled_key'),
      false,
    );
    expect(schedule.count, 1);
    expect(
      find.text('Enable prayer notifications to control individual alerts'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('Permission panel refreshes after system settings return', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const NotificationsPage()));
    await tester.pumpAndSettle();
    expect(find.text('System permission: Blocked'), findsOneWidget);
    // Keeping exact access blocked avoids triggering a reschedule in this test.
    access.status = const NotificationAccess(
      allowed: true,
      exactAlarms: false,
      pendingCount: 3,
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('System permission: Allowed'), findsOneWidget);
    expect(find.text('Allow exact alarms'), findsOneWidget);
  });
  testWidgets(
    'Remote config hides seasonal controls without clearing user preferences',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          notificationAccessServiceProvider.overrideWithValue(access),
          ramadanFeaturesProvider.overrideWith(_Flags.new),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        wrap(const NotificationsPage(), container: container),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byType(SeasonalNotificationControls),
        400,
      );
      await tester.pumpAndSettle();
      expect(find.text('Ramadan reminders'), findsWidgets);
      (container.read(ramadanFeaturesProvider.notifier) as _Flags).disable();
      await tester.pumpAndSettle();
      expect(find.text('Ramadan reminders'), findsNothing);
      expect(sl<SharedPreferences>().getBool('ramadan_suhoor'), true);
    },
  );
  testWidgets('History stays in sync after arrivals, read-all and deletion', (
    tester,
  ) async {
    await inbox.init();
    await tester.pumpWidget(wrap(const NotificationHistory(use24: true)));
    await tester.pumpAndSettle();
    expect(find.text('No reminders in your history'), findsOneWidget);
    await inbox.addUpdateAvailable(
      buildNumber: 11,
      title: 'Update available',
      body: 'A new version is ready',
    );
    await tester.pumpAndSettle();
    expect(find.text('Update available'), findsOneWidget);
    await tester.tap(find.byTooltip('Mark all read'));
    await tester.pumpAndSettle();
    expect(inbox.unreadCount, 0);
    await tester.tap(find.byTooltip('Delete from history'));
    await tester.pumpAndSettle();
    expect(find.text('Update available'), findsNothing);
    final saved =
        jsonDecode(
              sl<SharedPreferences>().getString('notification_inbox_items_v1')!,
            )
            as List;
    expect(saved, isEmpty);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Shared prayer dialog closes once after saving audio settings', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => PrayerNotificationSelectionDialog(
                  settings: AdhanSettings(sl<SharedPreferences>()),
                  mode: PrayerNotificationAudioMode.notification,
                  reciterId: 'abdulbaset',
                ),
              ),
              child: const Text('Open prayer settings'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open prayer settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Open prayer settings'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(schedule.count, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Scheduling failure reports saved preference without claiming delivery',
    (tester) async {
      schedule.fail = true;
      await tester.pumpWidget(wrap(const NotificationsPage()));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byType(PrayerNotificationControls),
        350,
      );
      final control = find
          .descendant(
            of: find.byType(PrayerNotificationControls),
            matching: find.byType(Switch),
          )
          .first;
      await tester.ensureVisible(control);
      await tester.pumpAndSettle();
      await tester.tap(control);
      await tester.pumpAndSettle();
      expect(
        sl<SharedPreferences>().getBool('prayer_notifications_enabled_key'),
        false,
      );
      expect(
        find.text(
          'Could not finish the change. Check permissions and retry; preferences may have been saved.',
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
