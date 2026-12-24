import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../providers/app_settings_provider.dart';
import '../providers/settings_actions_provider.dart';
import 'preference_components.dart';
import 'settings_action_feedback.dart';
import 'settings_labels.dart';

class CalculationMethodDialog extends ConsumerWidget {
  const CalculationMethodDialog({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final current = ref.watch(
      appSettingsProvider.select((s) => s.calculationMethodIndex),
    );
    final busy = ref.watch(
      settingsActionsProvider.select((s) => s.contains('prayer')),
    );
    return PreferenceSelectionDialog(
      title: l.settingsCalculation,
      options: calculationMethodLabels(l),
      selected: current,
      closeLabel: l.prayerCancel,
      busy: busy,
      onSelected: (index) async {
        final success = await performSettingsAction(
          context,
          ref,
          'prayer',
          () => ref
              .read(settingsActionsProvider.notifier)
              .calculationMethod(index),
        );
        if (success && context.mounted) Navigator.pop(context);
      },
    );
  }
}
