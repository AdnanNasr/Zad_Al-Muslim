import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:zad_al_muslim/core/constants/routes.dart';
import 'package:zad_al_muslim/core/extensions/color_ext.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/next_prayer_provider.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/pray_times_provider.dart';
import 'package:zad_al_muslim/features/settings/presentation/providers/app_settings_provider.dart';

// Keep the foreground independent of the app theme: the artwork is always blue.
const _cardNavy = Color(0xFF102E46);
const _cardCream = Color(0xFFFFF3CE);
const _cardSecondary = Color(0xFFE0EDF5);

class NextPrayerCard extends ConsumerWidget {
  const NextPrayerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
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
        color: _cardNavy,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(28),
        child: Ink(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                'assets/images/home/prayer_times_background.jpg',
              ),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          child: Ink(
            decoration: const BoxDecoration(
              // Darken even the moon so light text remains readable over it.
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xB3102E46), Color(0xE6102E46)],
              ),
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
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 20),
                        LinearProgressIndicator(
                          color: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: .1),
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
            SvgPicture.asset(
                      'assets/svgs/prayer-mat.svg',
                      width: 26,
                      height: 26,
                      colorFilter: ColorFilter.mode(
                        context.color.onPrimary,
                        BlendMode.srcIn,
                      ),
                    ),
            Text(
              l.homeNextPrayer,
              style: theme.textTheme.labelLarge?.copyWith(color: Colors.white),
            ),
            if (prayer.isVeryClose)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _cardCream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l.homePrayerSoon,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: _cardNavy,
                    fontWeight: FontWeight.w700,
                  ),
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
                color: Colors.white,
              ),
            );
            final timeWidget = Text(
              time,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: _cardCream,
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
            color: _cardNavy.withValues(alpha: .45),
            border: Border.all(color: Colors.white.withValues(alpha: .18)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.homeRemaining,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: _cardSecondary,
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
                    color: _cardCream,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Divider(height: 1, color: Colors.white.withValues(alpha: .2)),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                l.homeAllPrayers,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 12),
        Text(
          l.pray_times,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(message, style: const TextStyle(color: Colors.white)),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: _cardCream,
            foregroundColor: _cardNavy,
          ),
          child: Text(l.homeAllPrayers),
        ),
      ],
    );
  }
}
