import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/core/themes/app_theme.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/widgets/prayer_schedule_view.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/next_prayer_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/prayer_timeline_provider.dart';
import 'prayer_timeline_test.dart' show times;

void main() {
  final now = DateTime(2026, 12, 9, 11);
  for (final locale in ['ar', 'en', 'de']) {
    for (final dark in [false, true]) {
      for (final width in [320.0, 840.0]) {
        testWidgets(
          'Prayer schedule $locale dark=$dark width=$width text=200%',
          (tester) async {
            tester.view.physicalSize = Size(width, 900);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            var adjustments = 0;
            var notifications = 0;
            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  prayerClockProvider.overrideWith((_) => Stream.value(now)),
                  prayerIntervalProvider.overrideWith(
                    (_) => AsyncData(
                      resolvePrayerInterval(now: now, today: times(9)),
                    ),
                  ),
                ],
                child: MaterialApp(
                  locale: Locale(locale),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: dark ? AppTheme.dark : AppTheme.light,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: const TextScaler.linear(2)),
                    child: child!,
                  ),
                  home: Scaffold(
                    body: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            PrayerDateHeading(
                              date: now,
                              today: false,
                              onPrevious: () {},
                              onNext: () {},
                              onPick: () {},
                              onToday: () {},
                            ),
                            const PrayerHero(use24: false),
                            PrayerSchedule(
                              entity: times(9),
                              currentDay: true,
                              use24: false,
                              enabled: const [
                                true,
                                false,
                                true,
                                false,
                                true,
                                true,
                              ],
                              offsets: const [0, 0, 2, 0, -1, 0],
                              onNotification: () => notifications++,
                              onAdjust: (_, _) => adjustments++,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            final off = find.byIcon(Icons.notifications_off_outlined).first;
            await tester.ensureVisible(off);
            await tester.tap(off);
            expect(notifications, 1);
            final tune = find.byIcon(Icons.tune_rounded).first;
            await tester.ensureVisible(tune);
            await tester.tap(tune);
            expect(adjustments, 1);
            for (var i = 0; i < 10; i++) {
              await tester.drag(
                find.byType(Scrollable).first,
                const Offset(0, -400),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
            }
          },
        );
      }
    }
  }
}
