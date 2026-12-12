import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:zad_al_muslim/core/constants/surah_names.dart';
import 'package:zad_al_muslim/core/extensions/color_ext.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/features/quran/data/models/mark.dart';
import 'package:zad_al_muslim/features/quran/presentation/providers/mark.dart';

class ReadingProgressCard extends ConsumerWidget {
  const ReadingProgressCard({super.key, required this.onTap});
  static const totalPages = 604;
  final ValueChanged<Mark?> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mark = ref.watch(latestReadingMarkProvider);
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final l = AppLocalizations.of(context)!;
    final page = mark?.pageNumber.clamp(1, totalPages);
    final progress = (page ?? 0) / totalPages;
    final percentage = (NumberFormat.percentPattern(
      l.localeName,
    )..maximumFractionDigits = 1).format(progress);
    final numberFormat = NumberFormat.decimalPattern(l.localeName);
    final actionLabel = mark == null
        ? l.homeStartReading
        : l.homeContinueReading;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: c.primary.withValues(alpha: .18)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onTap(mark),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  Color.alphaBlend(
                    c.secondaryContainer.withValues(alpha: .38),
                    c.surface,
                  ),
                  Color.alphaBlend(
                    c.primaryContainer.withValues(alpha: .55),
                    c.surface,
                  ),
                ],
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stacked =
                        constraints.maxWidth < 260 ||
                        MediaQuery.textScalerOf(context).scale(16) > 24;
                    final heading = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.quran_kareem,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: c.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          mark == null
                              ? l.homeReadingHint
                              : SurahNames.getFormattedName(
                                  mark.surahNumber ?? 1,
                                ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: c.onSurfaceVariant,
                            height: 1.7,
                          ),
                        ),
                      ],
                    );
                    final artwork = _QuranArtwork(size: stacked ? 112 : 128);
                    if (stacked) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(child: artwork),
                          const SizedBox(height: 12),
                          heading,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: heading),
                        const SizedBox(width: 12),
                        artwork,
                      ],
                    );
                  },
                ),
                if (mark != null) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ReadingDetail(
                        icon: Icons.bookmark_outline_rounded,
                        label: '${l.homePage} ${numberFormat.format(page)}',
                      ),
                      if (mark.ayahNumber != null)
                        _ReadingDetail(
                          icon: SvgPicture.asset(
                            'assets/svgs/end-of-ayah.svg',
                            width: 15,
                            height: 15,
                            colorFilter: ColorFilter.mode(
                              context.color.primary,
                              BlendMode.srcIn,
                            ),
                          ),
                          label:
                              '${l.homeVerse} ${numberFormat.format(mark.ayahNumber)}',
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        l.homeReadingProgress,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        percentage,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    color: c.primary,
                    backgroundColor: c.primary.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(8),
                    semanticsLabel: l.homeReadingProgress,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.homePagesRemaining(totalPages - page!),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: c.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Divider(height: 1, color: c.primary.withValues(alpha: .12)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        actionLabel,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: c.onPrimary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadingDetail extends StatelessWidget {
  const _ReadingDetail({required this.icon, required this.label})
    : assert(icon is SvgPicture || icon is IconData);

  final Object icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: .7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.primary.withValues(alpha: .12)),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: icon is IconData
                    ? Icon(icon as IconData, size: 16, color: colors.primary)
                    : icon as SvgPicture,
              ),
            ),
            TextSpan(text: label),
          ],
        ),
        style: theme.textTheme.labelMedium?.copyWith(color: colors.onSurface),
      ),
    );
  }
}

class _QuranArtwork extends StatelessWidget {
  const _QuranArtwork({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * .82,
              height: size * .82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    colors.secondaryContainer.withValues(alpha: .9),
                    colors.secondaryContainer.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            Image.asset(
              'assets/images/home/quran_book.png',
              width: size,
              height: size,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ],
        ),
      ),
    );
  }
}
