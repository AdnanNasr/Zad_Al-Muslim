import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import '../../../../core/l10n/app_localizations.dart';
import '../providers/app_settings_provider.dart';
import 'settings_action_feedback.dart';

class FontSizeDialog extends ConsumerStatefulWidget {
  const FontSizeDialog({super.key});
  @override
  ConsumerState<FontSizeDialog> createState() => _FontSizeDialogState();
}

class _FontSizeDialogState extends ConsumerState<FontSizeDialog> {
  late double value;
  @override
  void initState() {
    super.initState();
    value = ref.read(appSettingsProvider).adkarFontSize.clamp(18, 40);
  }

  Future<void> save(double next) async {
    await performSettingsAction(
      context,
      ref,
      'font',
      () => ref.read(appSettingsProvider.notifier).setAdkarFontSize(next),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      title: Text(l.settingsAdkarFont),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.settingsFontHint,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              NumberFormat.decimalPattern(l.localeName).format(value.round()),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Slider(
              value: value,
              min: 18,
              max: 40,
              divisions: 22,
              label: NumberFormat.decimalPattern(
                l.localeName,
              ).format(value.round()),
              onChanged: (next) => setState(() => value = next),
              onChangeEnd: save,
            ),
            const SizedBox(height: 12),
            Text(
              l.settingsFontPreview,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: value,
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            setState(() => value = 24);
            save(24);
          },
          child: Text(l.settingsReset),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.settingsDone),
        ),
      ],
    );
  }
}
