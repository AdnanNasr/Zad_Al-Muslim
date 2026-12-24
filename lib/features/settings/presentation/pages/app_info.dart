import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../widgets/preference_components.dart';
import '../widgets/settings_sections.dart';
import 'custom_license_page.dart';
import 'privcy_policy_page.dart';
import 'terms_of_use_page.dart';

class AppInfo extends ConsumerWidget {
  const AppInfo({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.app_information)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PreferenceSection(
                title: l.settingsAbout,
                children: [
                  PreferenceTile(
                    title: l.privacy_policy,
                    icon: Icons.lock_outline,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PrivcyPolicyPage(),
                      ),
                    ),
                  ),
                  PreferenceTile(
                    title: l.terms_of_use,
                    icon: Icons.description_outlined,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const TermsOfUsePage()),
                    ),
                  ),
                  PreferenceTile(
                    title: l.settingsLicenses,
                    icon: Icons.verified_user_outlined,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CustomLicensePage(),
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
