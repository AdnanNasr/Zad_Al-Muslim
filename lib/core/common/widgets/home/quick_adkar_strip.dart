import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zad_al_muslim/core/common/providers/home_clock_provider.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/features/adkar/presentation/pages/adkar_details_page.dart';
import 'package:zad_al_muslim/features/adkar/presentation/providers/adkar_provider.dart';

class QuickAdkarStrip extends ConsumerWidget {
  const QuickAdkarStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final now = ref.watch(homeClockProvider).value ?? DateTime.now();
    final adkar = ref.watch(allAdkarProvider);
    // These categories are keys in the Arabic source dataset, not UI labels.
    final items = [
      (
        category: 'أذكار الصباح والمساء',
        title: l.homeMorningEvening,
        icon: Icons.wb_sunny_outlined,
      ),
      (
        category: 'أذكار النوم',
        title: l.homeSleep,
        icon: Icons.bedtime_outlined,
      ),
      (
        category: 'الأذكار بعد السلام من الصلاة',
        title: l.homeAfterPrayer,
        icon: Icons.mosque_outlined,
      ),
      (
        category: 'أذكار الاستيقاظ من النوم',
        title: l.homeWake,
        icon: Icons.alarm_rounded,
      ),
      (
        category: 'دعاء الهم والحزن',
        title: l.homeSadness,
        icon: Icons.favorite_outline,
      ),
      (
        category: 'الاستغفار والتوبة',
        title: l.homeForgiveness,
        icon: Icons.auto_awesome_outlined,
      ),
    ];
    final preferred = now.hour >= 4 && now.hour < 12
        ? 0
        : now.hour >= 21 || now.hour < 4
        ? 1
        : 2;
    items.insert(0, items.removeAt(preferred));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.homeAdkarShortcuts,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          adkar.when(
            data: (data) => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (index, item) in items.indexed)
                  Builder(
                    builder: (context) {
                      final entry = data
                          .where(
                            (value) => value.category.trim() == item.category,
                          )
                          .firstOrNull;
                      return Tooltip(
                        message: index == 0 ? l.homeRecommended : item.title,
                        child: ActionChip(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          side: BorderSide(color: c.outlineVariant),
                          avatar: Icon(
                            item.icon,
                            size: 18,
                            color: index == 0
                                ? c.onPrimaryContainer
                                : c.onSurfaceVariant,
                          ),
                          label: Text(item.title),
                          labelStyle: theme.textTheme.labelLarge?.copyWith(
                            color: index == 0
                                ? c.onPrimaryContainer
                                : c.onSurfaceVariant,
                          ),
                          backgroundColor: index == 0
                              ? c.primaryContainer
                              : c.surface,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          onPressed: entry == null
                              ? null
                              : () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AdkarDetailsPage(adkarEntity: entry),
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
              ],
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.homeAdkarError),
                TextButton.icon(
                  onPressed: () => ref.invalidate(allAdkarProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(l.homeRetry),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
