import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/widgets/manual_location_dialog.dart';

void main() {
  testWidgets('manual coordinates work without a city lookup or GPS', (
    tester,
  ) async {
    ManualLocationSelection? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return TextButton(
              onPressed: () async {
                selected = await showDialog<ManualLocationSelection>(
                  context: context,
                  builder: (_) => const ManualLocationDialog(),
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Berlin');
    await tester.enterText(fields.at(1), '52,52');
    await tester.enterText(fields.at(2), '13.405');
    await tester.tap(find.text('حفظ الموقع'));
    await tester.pumpAndSettle();
    expect(selected!.latitude, 52.52);
    expect(selected!.longitude, 13.405);
    expect(selected!.city, 'Berlin');
  });

  testWidgets('invalid coordinates keep the dialog open', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ManualLocationDialog())),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), '91');
    await tester.enterText(fields.at(2), 'NaN');
    await tester.tap(find.text('حفظ الموقع'));
    await tester.pumpAndSettle();
    expect(find.byType(ManualLocationDialog), findsOneWidget);
    expect(find.textContaining('أدخل رقمًا'), findsNWidgets(2));
  });
}
