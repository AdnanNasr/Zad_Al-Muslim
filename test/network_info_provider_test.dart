import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/common/providers/network_info_provider.dart';
import 'package:zad_al_muslim/core/constants/enums/my_enums.dart';
import 'package:zad_al_muslim/core/utils/location/providers/location_status_provider.dart';

void main() {
  testWidgets(
    'opening a network consumer preserves the watched location status',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final location = LocationStatusProvider(prefs);
      location.setStatus({
        LocationMessage.locationNotAllowed: 'Permission denied',
      });

      const channel = MethodChannel('dev.fluttercommunity.plus/connectivity');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (_) async => ['none'],
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        );
      });

      final container = ProviderContainer(
        overrides: [locationStatusProvider.overrideWith((ref) => location)],
      );
      final showPage = ValueNotifier(false);
      addTearDown(showPage.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, child) {
                ref.watch(locationStatusProvider);
                return ValueListenableBuilder<bool>(
                  valueListenable: showPage,
                  builder: (context, visible, child) => visible
                      ? Consumer(
                          builder: (context, ref, child) {
                            ref.watch(locationStatusProvider);
                            final network = ref.watch(networkInfoProvider);
                            return Text(network.name);
                          },
                        )
                      : const SizedBox.shrink(),
                );
              },
            ),
          ),
        ),
      );

      showPage.value = true;
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(container.read(locationStatusProvider), {
        LocationMessage.locationNotAllowed: 'Permission denied',
      });
      expect(
        container.read(networkInfoProvider),
        NetworkInfoState.notConnected,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await tester.pump(const Duration(seconds: 10));
    },
  );
}
