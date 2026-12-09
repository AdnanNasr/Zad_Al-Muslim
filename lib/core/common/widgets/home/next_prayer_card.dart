import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:zad_al_muslim/core/constants/routes.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/next_prayer_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/pray_times_provider.dart';
import 'package:zad_al_muslim/features/settings/presentation/providers/app_settings_provider.dart';

class NextPrayerCard extends ConsumerWidget {
  const NextPrayerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final c = Theme.of(context).colorScheme;
    final prayer = ref.watch(nextPrayerProvider);
    Future<void> openTimes() async {
      await Navigator.of(context).pushNamed(Routes.prayTimePage);
      if (context.mounted) {
        ref.read(selectedDateProvider.notifier).state = DateTime.now();
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        color: c.surface,
        clipBehavior: Clip.antiAlias,
        shape: OutlineInputBorder(
          borderSide: BorderSide(color: c.surfaceContainerHighest),
          borderRadius: BorderRadius.circular(28),
        ),
        child: InkWell(
          onTap: openTimes,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: prayer.when(
              data: (value) => value == null
                  ? _PrayerStatus(
                      message: l.homePrayerLocation,
                      icon: Icons.location_on_outlined,
                      onTap: openTimes,
                    )
                  : _PrayerContent(prayer: value),
              loading: () => Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.homePrayerLoading,
                      style: TextStyle(color: c.onPrimaryContainer),
                    ),
                    const SizedBox(height: 20),
                    LinearProgressIndicator(
                      color: c.onPrimaryContainer,
                      backgroundColor: c.onPrimaryContainer.withValues(
                        alpha: .1,
                      ),
                    ),
                  ],
                ),
              ),
              error: (_, _) => _PrayerStatus(
                message: l.homePrayerError,
                icon: Icons.cloud_off_outlined,
                onTap: openTimes,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PrayerContent extends ConsumerWidget {
  const _PrayerContent({required this.prayer});
  final NextPrayerInfo prayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final l = AppLocalizations.of(context)!;
    final use24Hours = ref.watch(
      appSettingsProvider.select((settings) => settings.use24HourFormat),
    );
    final time =
        (use24Hours ? DateFormat.Hm(l.localeName) : DateFormat.jm(l.localeName))
            .format(prayer.time);
    final name = switch (prayer.name) {
      'الفجر' => l.fajer,
      'الظهر' => l.duhur,
      'العصر' => l.asr,
      'المغرب' => l.magrib,
      'العشاء' => l.esha,
      _ => prayer.name,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(Icons.mosque_outlined, size: 20, color: c.onPrimaryContainer),
            Text(
              l.homeNextPrayer,
              style: theme.textTheme.labelLarge?.copyWith(
                color: c.onPrimaryContainer,
              ),
            ),
            if (prayer.isVeryClose)
              Text(
                l.homePrayerSoon,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: c.onPrimaryContainer,
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final nameWidget = Text(
              name,
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: c.onPrimaryContainer,
              ),
            );
            final timeWidget = Text(
              time,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: c.onPrimaryContainer,
              ),
            );
            if (constraints.maxWidth < 340 ||
                MediaQuery.textScalerOf(context).scale(16) > 24) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [nameWidget, const SizedBox(height: 4), timeWidget],
              );
            }
            return Row(
              children: [
                Expanded(child: nameWidget),
                const SizedBox(width: 16),
                timeWidget,
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.surface.withValues(alpha: .65),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.homeRemaining,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: c.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  prayer.digitalRemaining,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: c.onSurface,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                l.homeAllPrayers,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: c.onPrimaryContainer,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              size: 20,
              color: c.onPrimaryContainer,
            ),
          ],
        ),
      ],
    );
  }
}

class _PrayerStatus extends StatelessWidget {
  const _PrayerStatus({
    required this.message,
    required this.icon,
    required this.onTap,
  });
  final String message;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: c.onPrimaryContainer, size: 28),
        const SizedBox(height: 12),
        Text(
          l.pray_times,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: c.onPrimaryContainer,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(message, style: TextStyle(color: c.onPrimaryContainer)),
        const SizedBox(height: 12),
        FilledButton.tonal(onPressed: onTap, child: Text(l.homeAllPrayers)),
      ],
    );
  }
}
