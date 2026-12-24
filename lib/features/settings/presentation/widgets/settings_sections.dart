import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import '../../../../core/common/providers/theme_provider.dart';
import '../../../../core/common/providers/language_provider.dart';
import '../../../../core/constants/routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../pray_time/presentation/providers/user_address_provider.dart';
import '../providers/app_settings_provider.dart';
import '../providers/settings_actions_provider.dart';
import 'preference_components.dart';
import 'settings_action_feedback.dart';
import 'settings_labels.dart';
import 'language_dialog.dart';
import 'font_size_dialog.dart';
import 'calculation_method_dialog.dart';
import 'madhab_dialog.dart';

class PersonalizationSection extends ConsumerWidget {
  const PersonalizationSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return PreferenceSection(
      title: l.settingsPersonalization,
      children: [
        const _AppearanceTile(),
        const _LanguageTile(),
        const _AdkarFontTile(),
        PreferenceTile(
          title: l.settingsQuran,
          subtitle: l.settingsQuranHint,
          icon: Icons.menu_book_outlined,
          onTap: () =>
              Navigator.of(context).pushNamed(Routes.quranSettingsPage),
        ),
      ],
    );
  }
}

class _AppearanceTile extends ConsumerWidget {
  const _AppearanceTile();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final mode = ref.watch(themeProvider);
    final busy = ref.watch(
      settingsActionsProvider.select((s) => s.contains('theme')),
    );
    return PreferenceTile(
      title: l.settingsAppearance,
      icon: Icons.contrast_rounded,
      value: mode == ThemeMode.dark ? l.settingsDark : l.settingsLight,
      switchValue: mode == ThemeMode.dark,
      busy: busy,
      onChanged: busy
          ? null
          : (_) => performSettingsAction(
              context,
              ref,
              'theme',
              () => ref.read(themeProvider.notifier).toggleTheme(mode),
            ),
    );
  }
}

class _LanguageTile extends ConsumerWidget {
  const _LanguageTile();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final language = ref.watch(languageProvider);
    return PreferenceTile(
      title: l.app_language,
      icon: Icons.language_rounded,
      value: languageLabel(l, language),
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => const LanguageDialog(),
      ),
    );
  }
}

class _AdkarFontTile extends ConsumerWidget {
  const _AdkarFontTile();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final size = ref.watch(appSettingsProvider.select((s) => s.adkarFontSize));
    return PreferenceTile(
      title: l.settingsAdkarFont,
      icon: Icons.format_size_rounded,
      value: NumberFormat.decimalPattern(l.localeName).format(size.round()),
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => const FontSizeDialog(),
      ),
    );
  }
}

class PrayerPreferencesSection extends ConsumerWidget {
  const PrayerPreferencesSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return PreferenceSection(
      title: l.settingsPrayerLocation,
      children: [
        PreferenceTile(
          title: l.pray_times,
          icon: Icons.mosque_outlined,
          onTap: () => Navigator.of(context).pushNamed(Routes.prayTimePage),
        ),
        const _CalculationTile(),
        const _MadhabTile(),
        const _TimeFormatTile(),
        const _LocationTile(),
      ],
    );
  }
}

class _CalculationTile extends ConsumerWidget {
  const _CalculationTile();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final index = ref.watch(
      appSettingsProvider.select((s) => s.calculationMethodIndex),
    );
    final methods = calculationMethodLabels(l);
    return PreferenceTile(
      title: l.settingsCalculation,
      icon: Icons.calculate_outlined,
      value: methods[index.clamp(0, methods.length - 1)],
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => const CalculationMethodDialog(),
      ),
    );
  }
}

class _MadhabTile extends ConsumerWidget {
  const _MadhabTile();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final madhab = ref.watch(appSettingsProvider.select((s) => s.madhabIndex));
    return PreferenceTile(
      title: l.settingsMadhab,
      icon: Icons.wb_twilight_rounded,
      value: madhab == 0 ? l.settingsStandard : l.settingsHanafi,
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => const MadhabDialog(),
      ),
    );
  }
}

class _TimeFormatTile extends ConsumerWidget {
  const _TimeFormatTile();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final use24 = ref.watch(
      appSettingsProvider.select((s) => s.use24HourFormat),
    );
    final busy = ref.watch(
      settingsActionsProvider.select((s) => s.contains('timeFormat')),
    );
    final example = DateTime(2000, 1, 1, 18, 30);
    return PreferenceTile(
      title: l.settings24Hour,
      icon: Icons.schedule_rounded,
      value: (use24 ? DateFormat.Hm(l.localeName) : DateFormat.jm(l.localeName))
          .format(example),
      switchValue: use24,
      busy: busy,
      onChanged: busy
          ? null
          : (_) => performSettingsAction(
              context,
              ref,
              'timeFormat',
              ref.read(appSettingsProvider.notifier).toggle24HourFormat,
            ),
    );
  }
}

class _LocationTile extends ConsumerWidget {
  const _LocationTile();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final address = ref.watch(userAddressProvider).value;
    final busy = ref.watch(
      settingsActionsProvider.select((s) => s.contains('location')),
    );
    return PreferenceTile(
      title: l.settingsLocation,
      icon: Icons.location_on_outlined,
      value: address == null
          ? null
          : [
              address.locality,
              address.country,
            ].where((s) => s.isNotEmpty).join(', '),
      subtitle: address == null ? l.settingsLocationHint : null,
      busy: busy,
      onTap: () async {
        final confirmed = await confirmSetting(
          context,
          title: l.settingsLocation,
          message: l.settingsUpdateLocationConfirm,
          action: l.settingsLocation,
        );
        if (confirmed && context.mounted) {
          await performSettingsAction(
            context,
            ref,
            'location',
            ref.read(settingsActionsProvider.notifier).updateLocation,
            success: l.settingsLocationUpdated,
          );
        }
      },
    );
  }
}

Future<bool> confirmSetting(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool destructive = false,
}) async {
  final l = AppLocalizations.of(context)!;
  final c = Theme.of(context).colorScheme;
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.prayerCancel),
            ),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(
                      backgroundColor: c.error,
                      foregroundColor: c.onError,
                    )
                  : null,
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}

class SettingsDataSection extends ConsumerWidget {
  const SettingsDataSection({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final busy = ref.watch(settingsActionsProvider);
    return PreferenceSection(
      title: l.settingsData,
      children: [
        PreferenceTile(
          title: l.settingsDeleteLocation,
          subtitle: l.settingsDeleteHint,
          icon: Icons.location_off_outlined,
          destructive: true,
          busy: busy.contains('location'),
          onTap: () async {
            final confirmed = await confirmSetting(
              context,
              title: l.settingsDeleteLocation,
              message: l.settingsDeleteConfirm,
              action: l.settingsDelete,
              destructive: true,
            );
            if (confirmed && context.mounted) {
              await performSettingsAction(
                context,
                ref,
                'location',
                ref.read(settingsActionsProvider.notifier).deleteLocation,
                success: l.settingsDeleted,
              );
            }
          },
        ),
        PreferenceTile(
          title: l.settingsReset,
          subtitle: l.settingsResetHint,
          icon: Icons.restart_alt_rounded,
          destructive: true,
          busy: busy.contains('reset'),
          onTap: () async {
            final confirmed = await confirmSetting(
              context,
              title: l.settingsReset,
              message: l.settingsResetConfirm,
              action: l.settingsReset,
              destructive: true,
            );
            if (confirmed && context.mounted) {
              await performSettingsAction(
                context,
                ref,
                'reset',
                ref.read(settingsActionsProvider.notifier).reset,
                success: l.settingsResetDone,
              );
            }
          },
        ),
      ],
    );
  }
}

class SettingsFooter extends ConsumerWidget {
  const SettingsFooter({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final info = ref.watch(settingsPackageInfoProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Image.asset(
            'assets/images/icon-512.png',
            width: 32,
            height: 32,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 8),
          Text(l.homeBrand, style: Theme.of(context).textTheme.labelLarge),
          info.when(
            data: (value) => Text(
              '${l.version} ${value.version} (${value.buildNumber})',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            loading: () => const SizedBox(height: 16),
            error: (_, _) => TextButton(
              onPressed: () => ref.invalidate(settingsPackageInfoProvider),
              child: Text(l.settingsVersionUnavailable),
            ),
          ),
        ],
      ),
    );
  }
}
