import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../widgets/preference_components.dart';

class ImageCreditsPage extends StatelessWidget {
  const ImageCreditsPage({super.key});

  static const _artistUrl = 'https://mohamedhassanillustrations.com/';

  Future<void> _openLink(BuildContext context, String url) async {
    try {
      if (await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {
      // Report launch failures through the same feedback as an unavailable app.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.imageCreditsLinkError),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.imageCreditsTitle)),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  l.imageCreditsDescription,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                PreferenceSection(
                  title: l.imageCreditsArtist,
                  children: [
                    PreferenceTile(
                      title: 'Mohamed Hassan',
                      subtitle: l.imageCreditsWebsite,
                      icon: Icons.palette_outlined,
                      onTap: () => _openLink(context, _artistUrl),
                    ),
                  ],
                ),
                _ArtworkCredit(
                  title: l.imageCreditsMosque,
                  asset: 'assets/images/home/prayer_times_background.jpg',
                  sourceLabel: l.imageCreditsViewSource,
                  onTap: () => _openLink(
                    context,
                    '${_artistUrl}work/ramadan-kareem-moon-masjid-eid-4133790/',
                  ),
                ),
                const SizedBox(height: 16),
                _ArtworkCredit(
                  title: l.imageCreditsQuran,
                  asset: 'assets/images/home/quran_book.png',
                  sourceLabel: l.imageCreditsViewSource,
                  onTap: () => _openLink(
                    context,
                    '${_artistUrl}work/quran-islam-holy-book-religion-9670812/',
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArtworkCredit extends StatelessWidget {
  const _ArtworkCredit({
    required this.title,
    required this.asset,
    required this.sourceLabel,
    required this.onTap,
  });

  final String title, asset, sourceLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: theme.colorScheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Image.asset(
                asset,
                height: 160,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Mohamed Hassan',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(sourceLabel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
