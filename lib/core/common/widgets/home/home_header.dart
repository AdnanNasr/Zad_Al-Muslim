import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zad_al_muslim/core/common/providers/home_clock_provider.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/core/utils/notifications/notification_inbox_service.dart';

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final l = AppLocalizations.of(context)!;
    final now = ref.watch(homeClockProvider).value ?? DateTime.now();
    ref.listen(
      homeClockProvider,
      (_, _) => sl<NotificationInboxService>().reconcile(),
    );
    final hijri = HijriCalendar.fromDate(now);
    // Numeric Hijri dates avoid mutating the calendar package's global locale.
    final hijriDate = '${hijri.hDay} / ${hijri.hMonth} / ${hijri.hYear}';
    final date = DateFormat.yMMMMd(l.localeName).format(now);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: l.homeAbout,
                  onPressed: () => _showAbout(context),
                  icon: Image.asset(
                    'assets/images/icon-512.png',
                    width: 42,
                    height: 42,
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.homeBrand,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: c.onSurface,
                        ),
                      ),
                      Text(
                        l.homeCompanion,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: c.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ValueListenableBuilder<List<AppNotification>>(
                  valueListenable: sl<NotificationInboxService>().notifications,
                  builder: (context, notifications, _) {
                    final unread = notifications
                        .where((item) => !item.isRead)
                        .length;
                    return Badge(
                      isLabelVisible: unread > 0,
                      label: Text(unread > 99 ? '99+' : '$unread'),
                      child: IconButton.filledTonal(
                        style: IconButton.styleFrom(
                          backgroundColor: c.primary,
                          foregroundColor: c.onPrimary,
                          padding: const EdgeInsets.all(12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                        ),
                        tooltip: l.homeNotifications,
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed('/notifications_page'),
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _DateButton(
                  icon: Icons.nightlight_round,
                  label: l.homeHijri,
                  date: hijriDate,
                ),
                _DateButton(
                  icon: Icons.calendar_today_outlined,
                  label: l.homeGregorian,
                  date: date,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.icon,
    required this.label,
    required this.date,
  });
  final IconData icon;
  final String label;
  final String date;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.primary,
        backgroundColor: Theme.of(context).colorScheme.surface,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      icon: Icon(icon, size: 16),
      label: Text(date),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(label),
          content: Text(date, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.homeClose),
            ),
          ],
        ),
      ),
    );
  }
}

void _showAbout(BuildContext context) {
  final l = AppLocalizations.of(context)!;
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      icon: Icon(
        Icons.favorite_outline_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(l.homeBrand),
      content: Text(l.homeAboutBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.homeClose),
        ),
        FilledButton.icon(
          onPressed: () => SharePlus.instance.share(
            ShareParams(
              title: l.homeBrand,
              text:
                  '${l.homeBrand}\nhttps://play.google.com/store/apps/details?id=com.zad_al_muslim.adnan',
            ),
          ),
          icon: const Icon(Icons.share_outlined),
          label: Text(l.homeShare),
        ),
      ],
    ),
  );
}
