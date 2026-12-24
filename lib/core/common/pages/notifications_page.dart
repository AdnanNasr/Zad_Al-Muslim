import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/routes.dart';
import '../../l10n/app_localizations.dart';
import '../providers/notifications/notification_access_provider.dart';
import '../providers/notifications/notification_commands.dart';
import '../widgets/notifications/notification_controls.dart';
import '../widgets/notifications/notification_history.dart';
import '../../../features/settings/presentation/providers/app_settings_provider.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});
  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final previous = ref.read(notificationAccessProvider).value;
    ref.invalidate(notificationAccessProvider);
    try {
      final next = await ref.read(notificationAccessProvider.future);
      if (mounted &&
          previous?.blocked == true &&
          !next.blocked &&
          next.allowed == true) {
        await changeNotification(
          context,
          ref,
          'sync',
          ref.read(notificationCommandsProvider.notifier).sync,
        );
      }
    } catch (_) {
      /* The permission panel displays the retry action. */
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.notificationsTitle),
        actions: [
          IconButton(
            tooltip: l.settings,
            onPressed: () =>
                Navigator.of(context).pushNamed(Routes.settingsPage),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                const NotificationOverview(),
                const _ScheduleStatus(),
                const PrayerNotificationControls(),
                NotificationGroup(
                  title: l.notificationsDaily,
                  icon: Icons.schedule_outlined,
                  children: const [
                    DailyReminderControl(kind: DailyReminderKind.morning),
                    Divider(),
                    DailyReminderControl(kind: DailyReminderKind.evening),
                    Divider(),
                    DailyReminderControl(kind: DailyReminderKind.quran),
                  ],
                ),
                const SeasonalNotificationControls(),
                NotificationGroup(
                  title: l.notificationsHistory,
                  icon: Icons.history_rounded,
                  children: [
                    NotificationControl(
                      title: l.notificationsHistory,
                      subtitle: l.notificationsHistoryHint,
                      icon: Icons.inbox_outlined,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => NotificationHistory(
                            use24: ref
                                .read(appSettingsProvider)
                                .use24HourFormat,
                          ),
                        ),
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

class _ScheduleStatus extends ConsumerWidget {
  const _ScheduleStatus();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final status = ref.watch(notificationCommandsProvider);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (status.busy.isNotEmpty) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text(l.notificationsRefreshing, style: theme.textTheme.bodySmall),
          ],
          if (status.failed)
            Text(
              l.notificationsError,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          TextButton.icon(
            onPressed: status.busy.isNotEmpty
                ? null
                : () => changeNotification(
                    context,
                    ref,
                    'sync',
                    ref.read(notificationCommandsProvider.notifier).sync,
                  ),
            icon: const Icon(Icons.sync_rounded, size: 18),
            label: Text(l.notificationsRetry),
          ),
        ],
      ),
    );
  }
}
