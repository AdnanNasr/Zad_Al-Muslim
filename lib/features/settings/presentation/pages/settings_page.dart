import 'package:material_ui/material_ui.dart';
import 'image_credits_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../providers/settings_actions_provider.dart';
import '../widgets/preference_components.dart';
import '../widgets/settings_action_feedback.dart';
import '../widgets/settings_sections.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: MediaQuery.paddingOf(context).bottom + 24,
            ),
            children: [
              const PersonalizationSection(),
              const PrayerPreferencesSection(),
              PreferenceSection(
                title: l.notificationsTitle,
                children: [
                  PreferenceTile(
                    title: l.notificationsTitle,
                    subtitle: l.settingsNotificationHint,
                    icon: Icons.notifications_outlined,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(Routes.notificationsPage),
                  ),
                ],
              ),
              const SettingsDataSection(),
              const _SupportSection(),
              PreferenceSection(
                title: l.settingsAbout,
                children: [
                  PreferenceTile(
                    title: l.app_information,
                    subtitle: l.settingsAboutHint,
                    icon: Icons.info_outline_rounded,
                    onTap: () =>
                        Navigator.of(context).pushNamed(Routes.appInfo),
                  ),
                  PreferenceTile(
                    title: l.imageCreditsTitle,
                    subtitle: 'Mohamed Hassan',
                    icon: Icons.photo_library_outlined,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ImageCreditsPage(),
                      ),
                    ),
                  ),
                ],
              ),
              const SettingsFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SupportSection extends ConsumerWidget {
  const _SupportSection();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final busy = ref.watch(settingsActionsProvider);
    return PreferenceSection(
      title: l.settingsSupport,
      children: [
        PreferenceTile(
          title: l.settingsRate,
          icon: Icons.star_outline_rounded,
          subtitle: l.settingsRateHint,
          busy: busy.contains('rate'),
          onTap: () => performSettingsAction(
            context,
            ref,
            'rate',
            ref.read(settingsExternalActionsProvider).rate,
          ),
        ),
        PreferenceTile(
          title: l.settingsShare,
          icon: Icons.share_outlined,
          busy: busy.contains('share'),
          onTap: () => performSettingsAction(
            context,
            ref,
            'share',
            ref.read(settingsExternalActionsProvider).share,
          ),
        ),
      ],
    );
  }
}
