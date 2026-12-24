import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/common/providers/home_clock_provider.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/core/themes/app_theme.dart';
import 'package:zad_al_muslim/features/adkar/presentation/providers/adkar_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/next_prayer_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/user_address_provider.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_components.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_config.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_model.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_providers.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_widgets.dart';

class _PreviewConfig extends RamadanConfig {
  @override
  RamadanFeatures build() =>
      const RamadanFeatures(enabled: true, lastTen: true);
  void disable() {
    state = const RamadanFeatures();
  }
}

void main() {
  final now = DateTime(2027, 2, 8, 16);
  late ProviderContainer container;
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      ReadingPlanNotifier.key: ReadingPlan.create(1, 30, now).encode(),
      'ramadan_suhoor': true,
      'ramadan_reading': true,
    });
    sl.registerSingleton<SharedPreferences>(
      await SharedPreferences.getInstance(),
    );
    container = ProviderContainer(
      overrides: [
        ramadanFeaturesProvider.overrideWith(_PreviewConfig.new),
        prayerClockProvider.overrideWith((_) => Stream.value(now)),
        homeClockProvider.overrideWith((_) => Stream.value(now)),
        allAdkarProvider.overrideWith((_) async => []),
        userAddressProvider.overrideWith(_NoAddress.new),
        ramadanDaysProvider.overrideWith(
          (_) async => List.generate(
            30,
            (i) => RamadanDay(
              DateTime(2027, 2, 8 + i),
              DateTime(2027, 2, 8 + i, 5),
              DateTime(2027, 2, 8 + i, 18),
            ),
          ),
        ),
        ramadanContentProvider.overrideWith(
          (_) async => [
            (
              'اللهم اغفر لي ذنبي كله، دقه وجله، وأوله وآخره، وعلانيته وسره.',
              'مسلم 1/350',
            ),
          ],
        ),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await sl.unregister<SharedPreferences>();
  });
  Widget wrap(
    Widget child, {
    String locale = 'ar',
    double scale = 1,
    bool dark = false,
  }) => UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: Locale(locale),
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
    ),
  );
  for (final config in [
    ('ar', 320.0, 1.6, true),
    ('en', 448.0, 1.0, false),
    ('de', 360.0, 1.4, false),
    ('ar', 700.0, 1.0, false),
  ]) {
    for (final page in <String, Widget>{
      'hub': const RamadanHomePage(),
      'plan': const ReadingPlanPage(),
      'reminders': const RamadanRemindersPage(),
      'timetable': const RamadanTimetablePage(),
      'last ten': const RamadanLastTenPage(),
    }.entries) {
      testWidgets(
        '${page.key} fits ${config.$1} at ${config.$2} with text scale ${config.$3}',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(config.$2, 960);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            wrap(
              page.value,
              locale: config.$1,
              scale: config.$3,
              dark: config.$4,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -500),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets('countdown stays readable with the dark application theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(const Scaffold(body: RamadanTodayCard()), dark: true),
    );
    await tester.pumpAndSettle();
    final digits = find.text('02');
    final text = tester.widget<Text>(digits);
    final panel = tester.widget<Container>(
      find.ancestor(of: digits, matching: find.byType(Container)).first,
    );
    final background = (panel.decoration! as BoxDecoration).color!;
    final foregroundLuminance = text.style!.color!.computeLuminance();
    final backgroundLuminance = background.computeLuminance();
    final lighter = foregroundLuminance > backgroundLuminance
        ? foregroundLuminance
        : backgroundLuminance;
    final darker = foregroundLuminance < backgroundLuminance
        ? foregroundLuminance
        : backgroundLuminance;
    expect((lighter + .05) / (darker + .05), greaterThanOrEqualTo(4.5));
  });
  testWidgets('ornaments disappear immediately when Ramadan is disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(const Scaffold(body: RamadanHomeDecoration())),
    );
    expect(find.byType(RamadanGarland), findsOneWidget);
    (container.read(ramadanFeaturesProvider.notifier) as _PreviewConfig)
        .disable();
    await tester.pump();
    expect(find.byType(RamadanGarland), findsNothing);
  });
  testWidgets(
    'one-tap reading progress can be undone; schedule and settings stay separate',
    (tester) async {
      await tester.pumpWidget(wrap(const ReadingPlanPage(), locale: 'en'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text('Feb 9, 2027'), findsNothing);
      await tester.tap(find.text('Mark today as read'));
      await tester.pumpAndSettle();
      expect(container.read(readingPlanProvider)!.nextPage, 22);
      expect(find.text('Today’s reading completed'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(container.read(readingPlanProvider)!.nextPage, 1);
      await tester.tap(find.text('Adjust plan'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('new plan form and validation fit a narrow screen', (
    tester,
  ) async {
    await sl<SharedPreferences>().remove(ReadingPlanNotifier.key);
    container.invalidate(readingPlanProvider);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      wrap(const ReadingPlanPage(), locale: 'de', scale: 1.4),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.ensureVisible(find.text('Plan speichern'));
    await tester.tap(find.text('Plan speichern'));
    await tester.pumpAndSettle();
    expect(container.read(readingPlanProvider), isNull);
    expect(tester.takeException(), isNull);
  });
}

class _NoAddress extends UserAddressNotifier {
  @override
  Future<Never?> build() async => null;
}
