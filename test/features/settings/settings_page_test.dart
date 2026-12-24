import 'package:zad_al_muslim/features/settings/presentation/providers/app_settings_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:zad_al_muslim/features/settings/presentation/widgets/preference_components.dart';
import 'package:zad_al_muslim/features/settings/presentation/pages/custom_license_page.dart';
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/common/providers/theme_provider.dart';
import 'package:zad_al_muslim/core/common/providers/language_provider.dart';
import 'package:zad_al_muslim/core/constants/enums/my_enums.dart';
import 'package:zad_al_muslim/core/constants/routes.dart';
import 'package:zad_al_muslim/core/constants/shared_pref_keys.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/core/themes/app_theme.dart';
import 'package:zad_al_muslim/core/utils/location/location_locator.dart';
import 'package:zad_al_muslim/features/pray_time/domain/entities/user_address_entity.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/user_address_provider.dart';
import 'package:zad_al_muslim/features/settings/presentation/pages/settings_page.dart';
import 'package:zad_al_muslim/features/settings/presentation/pages/app_info.dart';
import 'package:zad_al_muslim/features/settings/presentation/widgets/font_size_dialog.dart';
import 'package:zad_al_muslim/features/settings/presentation/widgets/calculation_method_dialog.dart';
import 'package:zad_al_muslim/features/settings/presentation/widgets/madhab_dialog.dart';
import 'package:zad_al_muslim/features/settings/presentation/providers/settings_actions_provider.dart';
import 'settings_actions_test.dart' show RecordingLocation;

class _Address extends UserAddressNotifier {
  @override
  FutureOr<UserAddressEntity?> build() =>
      UserAddressEntity(country: 'Deutschland', locality: 'Berlin');
}

class _Theme extends ThemeProvider {
  _Theme(bool dark) {
    state = dark ? ThemeMode.dark : ThemeMode.light;
  }
}

class _Language extends LanguageProvider {
  _Language(String language) {
    state = AppLocale.values.byName(language);
  }
}

class _External extends SettingsExternalActions {
  int shares = 0;
  int ratings = 0;
  @override
  Future<void> share() async {
    shares++;
  }

  @override
  Future<void> rate() async {
    ratings++;
  }
}

void main() {
  late ProviderContainer container;
  late RecordingLocation locator;
  late _External external;
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      SharedPrefKeys.lat: 52.5,
      SharedPrefKeys.long: 13.4,
    });
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(prefs);
    locator = RecordingLocation(prefs);
    sl.registerSingleton<LocationLocatorImpl>(locator);
    external = _External();
    PackageInfo.setMockInitialValues(
      appName: 'Zad',
      packageName: 'test.app',
      version: '9.8.7',
      buildNumber: '321',
      buildSignature: '',
    );
  });
  tearDown(() async {
    container.dispose();
    await sl.reset();
  });
  Widget wrap(
    Widget child, {
    String locale = 'en',
    bool dark = false,
    double scale = 1,
    bool reactive = false,
  }) {
    container = ProviderContainer(
      overrides: [
        userAddressProvider.overrideWith(_Address.new),
        themeProvider.overrideWith((_) => _Theme(dark)),
        languageProvider.overrideWith((_) => _Language(locale)),
        settingsExternalActionsProvider.overrideWithValue(external),
        settingsLicensesProvider.overrideWith(
          (_) async => {
            'Example package': [
              const LicenseEntryWithLineBreaks([
                'Example package',
              ], 'Example license content'),
            ],
          },
        ),
      ],
    );
    return UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) => MaterialApp(
          locale: Locale(reactive ? ref.watch(languageProvider).name : locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ref.watch(themeProvider),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: child,
          routes: {
            Routes.notificationsPage: (_) => Scaffold(
              appBar: AppBar(),
              body: const Text('Notification destination'),
            ),
            Routes.quranSettingsPage: (_) => Scaffold(
              appBar: AppBar(),
              body: const Text('Quran destination'),
            ),
            Routes.prayTimePage: (_) => Scaffold(
              appBar: AppBar(),
              body: const Text('Prayer destination'),
            ),
            Routes.appInfo: (_) => const AppInfo(),
          },
        ),
      ),
    );
  }

  for (final locale in ['ar', 'en', 'de']) {
    for (final dark in [false, true]) {
      for (final width in [320.0, 840.0]) {
        testWidgets('Settings $locale dark=$dark width=$width text=200%', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            wrap(const SettingsPage(), locale: locale, dark: dark, scale: 2),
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
          await tester.scrollUntilVisible(
            find.textContaining('9.8.7 (321)'),
            350,
          );
          await tester.pumpAndSettle();
          expect(find.textContaining('9.8.7 (321)'), findsOneWidget);
        });
      }
    }
  }
  testWidgets(
    'Theme and language change immediately and retain existing preference keys',
    (tester) async {
      await tester.pumpWidget(wrap(const SettingsPage(), reactive: true));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(container.read(themeProvider), ThemeMode.dark);
      expect(sl<SharedPreferences>().getBool('darkmode'), true);
      await tester.tap(find.text('App Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Deutsch').last);
      await tester.pumpAndSettle();
      expect(container.read(languageProvider), AppLocale.de);
      expect(sl<SharedPreferences>().getString('lang'), 'de');
      expect(find.text('Einstellungen'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final restoredTheme = ThemeProvider();
      await restoredTheme.loadTheme();
      expect(restoredTheme.state, ThemeMode.dark);
      restoredTheme.dispose();
      final restoredLanguage = LanguageProvider();
      await restoredLanguage.loadlang();
      expect(restoredLanguage.state, AppLocale.de);
      restoredLanguage.dispose();
    },
  );
  testWidgets(
    'Existing notification, Quran and prayer destinations stay reachable',
    (tester) async {
      await tester.pumpWidget(wrap(const SettingsPage()));
      await tester.pumpAndSettle();
      for (final (label, destination) in [
        ('Quran preferences', 'Quran destination'),
        ('Prayer Times', 'Prayer destination'),
        ('Notifications', 'Notification destination'),
      ]) {
        final tile = find.byWidgetPredicate(
          (widget) => widget is PreferenceTile && widget.title == label,
        );
        await tester.scrollUntilVisible(tile, 300);
        await tester.pumpAndSettle();
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(find.text(destination), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    },
  );
  testWidgets(
    'Destructive location action confirms before deleting and cancellation preserves data',
    (tester) async {
      await tester.pumpWidget(wrap(const SettingsPage()));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Delete location data'), 350);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete location data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(locator.deletions, 0);
      await tester.tap(find.text('Delete location data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(locator.deletions, 1);
      expect(sl<SharedPreferences>().getDouble(SharedPrefKeys.lat), isNull);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Rating and sharing use existing actions', (tester) async {
    await tester.pumpWidget(wrap(const SettingsPage()));
    await tester.pumpAndSettle();
    for (final label in ['Rate the app', 'Share the app']) {
      await tester.scrollUntilVisible(find.text(label), 350);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(external.ratings, 1);
    expect(external.shares, 1);
  });
  for (final dialog in [
    const FontSizeDialog(),
    const CalculationMethodDialog(),
    const MadhabDialog(),
  ]) {
    testWidgets(
      '${dialog.runtimeType} fits small screens with large German text',
      (tester) async {
        tester.view.physicalSize = const Size(320, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          wrap(
            Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => dialog,
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
            locale: 'de',
            dark: true,
            scale: 2,
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('About shows actual package version and opens license details', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const AppInfo()));
    await tester.pumpAndSettle();
    expect(find.textContaining('9.8.7 (321)'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    await tester.tap(find.text('Open-source licenses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Example package'));
    await tester.pumpAndSettle();
    expect(find.text('Example license content'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Font preview saves the selected size and restores it from the same key',
    (tester) async {
      await tester.pumpWidget(wrap(const SettingsPage()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remembrance text size'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Slider), const Offset(100, 0));
      await tester.pumpAndSettle();
      final size = container.read(appSettingsProvider).adkarFontSize;
      expect(size, greaterThan(24));
      expect(sl<SharedPreferences>().getDouble('adkar_font_size_key'), size);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      final restored = AppSettingsNotifier(sl<SharedPreferences>());
      expect(restored.state.adkarFontSize, size);
      restored.dispose();
    },
  );
}
