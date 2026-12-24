import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/common/providers/network_info_provider.dart';
import 'package:zad_al_muslim/core/constants/enums/my_enums.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/errors/failures.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/core/themes/app_theme.dart';
import 'package:zad_al_muslim/core/utils/location/location_locator.dart';
import 'package:zad_al_muslim/core/utils/location/providers/service_status_provider.dart';
import 'package:zad_al_muslim/features/pray_time/data/models/prayer_adjustments_model.dart';
import 'package:zad_al_muslim/features/pray_time/domain/entities/prayer_times_entity.dart';
import 'package:zad_al_muslim/features/pray_time/domain/entities/user_address_entity.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/pages/pray_time_page.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/next_prayer_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/pray_times_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/prayer_adjustments_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/prayer_timeline_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/user_address_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/widgets/prayer_schedule_view.dart';
import 'prayer_timeline_test.dart' show times;

class _Offline extends StateNotifier<NetworkInfoState>
    implements NetworkInfoNotifier {
  _Offline() : super(NetworkInfoState.notConnected);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Adjustments extends StateNotifier<AsyncValue<PrayerAdjustmentsModel>>
    implements PrayerAdjustmentsNotifier {
  _Adjustments() : super(AsyncData(PrayerAdjustmentsModel()));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoAddress extends UserAddressNotifier {
  @override
  FutureOr<UserAddressEntity?> build() => null;
}

class _NoLocation extends LocationLocatorImpl {
  _NoLocation(super.preferences);
  @override
  Future<Either<Failure, Position>> determinePosition() async =>
      Left(LocationFailure('denied'));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<SharedPreferences>(prefs);
    sl.registerSingleton<LocationLocatorImpl>(_NoLocation(prefs));
  });
  tearDown(() => sl.reset());
  Widget wrap({AsyncValue<PrayerTimesEntity?>? state}) => ProviderScope(
    overrides: [
      networkInfoProvider.overrideWith((_) => _Offline()),
      serviceStatusProvider.overrideWith((_) => const Stream.empty()),
      prayerAdjustmentsProvider.overrideWith((_) => _Adjustments()),
      userAddressProvider.overrideWith(_NoAddress.new),
      selectedDatePrayerTimesProvider.overrideWith(
        (_) =>
            state?.when(
              data: (value) => Future.value(value),
              loading: () => Completer<PrayerTimesEntity?>().future,
              error: (e, s) => Future.error(e, s),
            ) ??
            Future.value(times(9)),
      ),
      prayerIntervalProvider.overrideWith((_) => const AsyncData(null)),
      prayerClockProvider.overrideWith((_) => Stream.value(DateTime.now())),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      home: const PrayTimePage(),
    ),
  );

  testWidgets('Other days hide live hero; today action restores it', (
    tester,
  ) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();
    expect(find.byType(PrayerHero), findsOneWidget);
    await tester.tap(find.byTooltip('Next day'));
    await tester.pumpAndSettle();
    expect(find.byType(PrayerHero), findsNothing);
    expect(find.text('Selected day’s schedule'), findsOneWidget);
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.byType(PrayerHero), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final (label, state) in <(String, AsyncValue<PrayerTimesEntity?>)>[
    ('missing location', const AsyncData(null)),
    ('loading', const AsyncLoading()),
    ('error', AsyncError(Exception('offline'), StackTrace.current)),
  ]) {
    testWidgets('$label keeps date and location actions available', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(state: state));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(PrayerDateHeading), findsOneWidget);
      expect(find.text('Choose a city'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
