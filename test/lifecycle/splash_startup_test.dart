import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zad_al_muslim/core/lifecycle/splash_startup.dart';

void main() {
  testWidgets('first frame releases splash before a pending location request', (
    tester,
  ) async {
    final location = Completer<void>();
    final events = <String>[];
    Future<void>? startup;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      startup = finishSplashStartup(
        removeSplash: () => events.add('splash removed'),
        initializeLocation: () {
          events.add('location requested');
          return location.future;
        },
      );
    });

    await tester.pumpWidget(const SizedBox.shrink());
    expect(events, ['splash removed', 'location requested']);
    await tester.pump(const Duration(minutes: 1));
    expect(events.where((e) => e == 'splash removed'), hasLength(1));
    expect(tester.takeException(), isNull);

    location.complete();
    await startup;
  });

  test(
    'location failure does not leave splash visible or escape startup',
    () async {
      var removed = false;
      await finishSplashStartup(
        removeSplash: () => removed = true,
        initializeLocation: () async => throw StateError('GPS unavailable'),
      );
      expect(removed, isTrue);
    },
  );

  test('no location request still releases splash once', () async {
    var removals = 0;
    await finishSplashStartup(
      removeSplash: () => removals++,
      initializeLocation: () async {},
    );
    expect(removals, 1);
  });
}
