import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zad_al_muslim/core/constants/surah_names.dart';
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        color: Color.alphaBlend(
          c.secondaryContainer.withValues(alpha: .3),
          c.surface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: c.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onTap(mark),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: c.secondaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: c.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mark == null
                                ? l.homeStartReading
                                : l.homeContinueReading,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            mark == null
                                ? l.homeReadingHint
                                : '${SurahNames.getFormattedName(mark.surahNumber ?? 1)} · ${l.homePage} $page${mark.ayahNumber == null ? '' : ' · ${l.homeVerse} ${mark.ayahNumber}'}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: c.onSurfaceVariant,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: c.onSurfaceVariant,
                    ),
                  ],
                ),
                if (mark != null) ...[
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    borderRadius: BorderRadius.circular(8),
                    semanticsLabel: l.homeReadingProgress,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${l.homeReadingProgress} · $percentage · ${l.homePagesRemaining(totalPages - page!)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: c.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
