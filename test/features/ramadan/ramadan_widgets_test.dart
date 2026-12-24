import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/core/utils/notifications/notification_tap_handler.dart';
import 'package:zad_al_muslim/features/adkar/presentation/providers/adkar_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/next_prayer_provider.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_config.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_model.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_providers.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_widgets.dart';
import 'package:zad_al_muslim/main.dart';

class ManualConfig extends RamadanConfig {
  @override
  RamadanFeatures build() => const RamadanFeatures();
  @override
  Future<void> refresh() async {}
  void change(bool enabled, bool lastTen) {
    state = RamadanFeatures(enabled: enabled, lastTen: lastTen);
  }
}

Widget app(ProviderContainer container, Widget child) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: appNavigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
        routes: {
          '/ramadan/plan': (_) =>
              const RamadanGuard(child: Text('seasonal plan')),
        },
      ),
    );
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'open routes disappear on disable; stale route and notification remain blocked',
    (tester) async {
      final container = ProviderContainer(
        overrides: [ramadanFeaturesProvider.overrideWith(ManualConfig.new)],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        app(container, const Scaffold(body: Text('home'))),
      );
      final config =
          container.read(ramadanFeaturesProvider.notifier) as ManualConfig;
      config.change(true, true);
      appNavigatorKey.currentState!.pushNamed('/ramadan/plan');
      await tester.pumpAndSettle();
      expect(find.text('seasonal plan'), findsOneWidget);
      config.change(false, true);
      await tester.pumpAndSettle();
      expect(find.text('seasonal plan'), findsNothing);
      expect(find.text('Seasonal features are disabled'), findsOneWidget);
      appNavigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      await NotificationTapHandler.handle('ramadan_plan');
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      appNavigatorKey.currentState!.pushNamed('/ramadan/plan');
      await tester.pumpAndSettle();
      expect(find.text('Seasonal features are disabled'), findsOneWidget);
    },
  );
  testWidgets('last ten route needs both flags', (tester) async {
    final container = ProviderContainer(
      overrides: [ramadanFeaturesProvider.overrideWith(ManualConfig.new)],
    );
    addTearDown(container.dispose);
    final config =
        container.read(ramadanFeaturesProvider.notifier) as ManualConfig;
    for (final flags in [
      (false, false),
      (false, true),
      (true, false),
      (true, true),
    ]) {
      config.change(flags.$1, flags.$2);
      await tester.pumpWidget(
        app(
          container,
          const RamadanGuard(lastTen: true, child: Text('last ten content')),
        ),
      );
      await tester.pump();
      expect(
        find.text('last ten content'),
        flags.$1 && flags.$2 ? findsOneWidget : findsNothing,
      );
    }
  });
  testWidgets('card changes at Maghrib and displays real next Fajr', (
    tester,
  ) async {
    final clock = Stream<DateTime>.value(DateTime(2027, 2, 8, 18));
    final container = ProviderContainer(
      overrides: [
        ramadanFeaturesProvider.overrideWith(ManualConfig.new),
        prayerClockProvider.overrideWith((_) => clock),
        allAdkarProvider.overrideWith((_) async => []),
        ramadanDaysProvider.overrideWith(
          (_) async => [
            RamadanDay(
              DateTime(2027, 2, 8),
              DateTime(2027, 2, 8, 5),
              DateTime(2027, 2, 8, 18),
            ),
            RamadanDay(
              DateTime(2027, 2, 9),
              DateTime(2027, 2, 9, 4, 57),
              DateTime(2027, 2, 9, 18, 1),
            ),
          ],
        ),
      ],
    );
    addTearDown(container.dispose);
    (container.read(ramadanFeaturesProvider.notifier) as ManualConfig).change(
      true,
      false,
    );
    await tester.pumpWidget(
      app(container, const Scaffold(body: RamadanTodayCard())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tomorrow’s Fajr: 04:57'), findsOneWidget);
  });
  test('plan survives a new provider container and disabling flags', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(prefs);
    addTearDown(() => sl.unregister<SharedPreferences>());
    final first = ProviderContainer();
    final date = DateTime(2027, 2, 8);
    await first
        .read(readingPlanProvider.notifier)
        .save(ReadingPlan.create(10, 30, date).recordThrough(25, date));
    first.dispose();
    final reopened = ProviderContainer();
    addTearDown(reopened.dispose);
    expect(reopened.read(ramadanFeaturesProvider).enabled, false);
    expect(reopened.read(readingPlanProvider)!.nextPage, 26);
    expect(reopened.read(readingPlanProvider)!.target(date), 29);
  });
  test(
    'last-ten content comes from assets and every text has a source',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final content = await container.read(ramadanContentProvider.future);
      expect(content.length, 20);
      expect(
        content.every((item) => item.$1.isNotEmpty && item.$2.isNotEmpty),
        true,
      );
      expect(
        content.where((item) => item.$2.startsWith('صحيح البخاري')).length,
        3,
      );
    },
  );
}
