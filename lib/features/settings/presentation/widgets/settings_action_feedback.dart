import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../providers/settings_actions_provider.dart';

Future<bool> performSettingsAction(
  BuildContext context,
  WidgetRef ref,
  String key,
  Future<void> Function() action, {
  String? success,
}) async {
  try {
    final completed = await ref
        .read(settingsActionsProvider.notifier)
        .run(key, action);
    if (!completed) return false;
    if (context.mounted && success != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(success)));
    }
    return true;
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is SettingsLinkUnavailable
                ? AppLocalizations.of(context)!.settingsLinkUnavailable
                : AppLocalizations.of(context)!.settingsError,
          ),
        ),
      );
    }
    return false;
  }
}
