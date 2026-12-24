import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/common/providers/language_provider.dart';
import '../../../../core/constants/enums/my_enums.dart';
import '../providers/settings_actions_provider.dart';
import 'preference_components.dart';
import 'settings_action_feedback.dart';
import 'settings_labels.dart';

class LanguageDialog extends ConsumerWidget {
  const LanguageDialog({super.key, this.onLanguageSelected});
  final void Function(AppLocale language)? onLanguageSelected;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final current = ref.watch(languageProvider);
    final busy = ref.watch(
      settingsActionsProvider.select((s) => s.contains('language')),
    );
    return PreferenceSelectionDialog(
      title: l.app_language,
      options: AppLocale.values
          .map((locale) => languageLabel(l, locale))
          .toList(),
      selected: current.index,
      closeLabel: l.prayerCancel,
      busy: busy,
      onSelected: (index) async {
        final value = AppLocale.values[index];
        final success = await performSettingsAction(
          context,
          ref,
          'language',
          () => ref
              .read(languageProvider.notifier)
              .changeLanguage(appLocal: value),
        );
        if (success && context.mounted) {
          onLanguageSelected?.call(value);
          Navigator.pop(context);
        }
      },
    );
  }
}
