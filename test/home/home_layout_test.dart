import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/common/pages/home/home_page.dart';
import 'package:zad_al_muslim/core/common/providers/daily_content_provider.dart';
import 'package:zad_al_muslim/core/common/providers/home_clock_provider.dart';
import 'package:zad_al_muslim/core/common/widgets/home/reading_progress_card.dart';
import 'package:zad_al_muslim/core/common/widgets/home/today_duaa.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/core/themes/app_theme.dart';
import 'package:zad_al_muslim/core/utils/notifications/notification_inbox_service.dart';
import 'package:zad_al_muslim/features/adkar/presentation/providers/adkar_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/next_prayer_provider.dart';
import 'package:zad_al_muslim/features/quran/data/models/mark.dart';
import 'package:zad_al_muslim/features/quran/presentation/providers/mark.dart';

void main() {
  final now = DateTime(2026, 12, 8, 12);
  final mark = Mark()
    ..pageNumber = 100
    ..surahNumber = 4
    ..ayahNumber = 12;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(prefs);
    sl.registerSingleton<NotificationInboxService>(
      NotificationInboxService(prefs),
    );
  });
  tearDown(() async {
    sl<NotificationInboxService>().notifications.dispose();
    await sl.reset();
  });

  Widget wrap(
    Widget child, {
    String locale = 'ar',
    bool dark = false,
    ThemeMode? mode,
    double scale = 1,
    Mark? reading,
    AsyncValue<NextPrayerInfo?>? prayer,
  }) {
    return ProviderScope(
      overrides: [
        homeClockProvider.overrideWith((_) => Stream.value(now)),
        nextPrayerProvider.overrideWith(
          (_) =>
              prayer ??
              AsyncData(
                NextPrayerInfo(
                  name: 'الظهر',
                  time: now,
                  remaining: const Duration(minutes: 5),
                  icon: Icons.wb_sunny,
                ),
              ),
        ),
        latestReadingMarkProvider.overrideWith((_) => reading),
        allAdkarProvider.overrideWith((_) async => []),
        dailyDuaaProvider.overrideWith(
          (_) async =>
              'اللهم آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار. ' * 8,
        ),
      ],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode ?? (dark ? ThemeMode.dark : ThemeMode.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: child,
      ),
    );
  }

  for (final locale in ['ar', 'en', 'de']) {
    for (final dark in [false, true]) {
      for (final config in [(320.0, 1.0), (320.0, 2.0), (840.0, 1.0)]) {
        testWidgets(
          'Home $locale dark=$dark width=${config.$1} scale=${config.$2}',
          (tester) async {
            tester.view.reset();
            tester.view.physicalSize = Size(config.$1, 900);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              wrap(
                const HomePage(),
                locale: locale,
                dark: dark,
                scale: config.$2,
                reading: mark,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            final scroll = find.byType(Scrollable).first;
            for (var i = 0; i < 10; i++) {
              await tester.drag(scroll, const Offset(0, -450));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
            }
            expect(find.byType(TodayDuaa), findsOneWidget);
            await tester.pumpWidget(const SizedBox.shrink());
          },
        );
      }
    }
  }

  testWidgets(
    'Reading action passes the saved position and supports a fresh start',
    (tester) async {
      Mark? opened;
      var taps = 0;
      for (final reading in [null, mark]) {
        await tester.pumpWidget(
          wrap(
            Scaffold(
              body: ReadingProgressCard(
                onTap: (value) {
                  opened = value;
                  taps++;
                },
              ),
            ),
            reading: reading,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ReadingProgressCard));
        expect(opened, same(reading));
        await tester.pumpWidget(const SizedBox.shrink());
      }
      expect(taps, 2);
    },
  );

  testWidgets(
    'Prayer loading, missing location and error states fit large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final value in <AsyncValue<NextPrayerInfo?>>[
        const AsyncLoading(),
        const AsyncData(null),
        AsyncError(Exception('offline'), StackTrace.current),
      ]) {
        await tester.pumpWidget(
          wrap(const HomePage(), locale: 'de', scale: 2, prayer: value),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );
  testWidgets(
    'Home follows system brightness without a theme provider override',
    (tester) async {
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      for (final brightness in Brightness.values) {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        await tester.pumpWidget(wrap(const HomePage(), mode: ThemeMode.system));
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.byType(HomePage))).brightness,
          brightness,
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('Daily supplication can expand and collapse at large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const Scaffold(body: SingleChildScrollView(child: TodayDuaa())),
        locale: 'en',
        scale: 2,
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Read full supplication'));
    await tester.tap(find.text('Read full supplication'));
    await tester.pumpAndSettle();
    expect(find.text('Show less'), findsOneWidget);
    await tester.ensureVisible(find.text('Show less'));
    await tester.tap(find.text('Show less'));
    await tester.pumpAndSettle();
    expect(find.text('Read full supplication'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
