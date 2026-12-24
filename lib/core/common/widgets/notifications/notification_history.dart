import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show DateFormat;
import '../../../di/injection_container.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/notifications/notification_inbox_service.dart';

class NotificationHistory extends StatefulWidget {
  const NotificationHistory({super.key, required this.use24});
  final bool use24;
  @override
  State<NotificationHistory> createState() => _NotificationHistoryState();
}

class _NotificationHistoryState extends State<NotificationHistory> {
  final _inbox = sl<NotificationInboxService>();
  bool _loading = true;
  bool _failed = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      await _inbox.reconcile();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _action(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.notificationsError),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.notificationsHistory),
        actions: [
          IconButton(
            tooltip: l.notificationsReadAll,
            onPressed: () => _action(_inbox.markAllRead),
            icon: const Icon(Icons.done_all_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _failed
              ? Center(
                  child: TextButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh),
                    label: Text(l.homeRetry),
                  ),
                )
              : ValueListenableBuilder<List<AppNotification>>(
                  valueListenable: _inbox.notifications,
                  builder: (context, items, _) => ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.notificationsHistoryHint,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: c.onSurfaceVariant,
                                  height: 1.7,
                                ),
                              ),
                              if (items.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 40,
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.notifications_none_rounded,
                                        size: 48,
                                        color: c.secondary,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        l.notificationsEmpty,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      }
                      final item = items[index - 1];
                      final icon = item.id.startsWith('prayer_')
                          ? Icons.mosque_outlined
                          : item.id.startsWith('quran_reading')
                          ? Icons.menu_book_outlined
                          : item.id.startsWith('morning_adkar')
                          ? Icons.wb_sunny_outlined
                          : item.id.startsWith('evening_adkar')
                          ? Icons.nightlight_outlined
                          : item.id.startsWith('optional_update')
                          ? Icons.system_update_alt
                          : Icons.notifications_outlined;
                      final date = DateFormat.yMMMd(
                        l.localeName,
                      ).format(item.createdAt.toLocal());
                      final time =
                          (widget.use24
                                  ? DateFormat.Hm(l.localeName)
                                  : DateFormat.jm(l.localeName))
                              .format(item.createdAt.toLocal());
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          color: item.isRead ? c.surface : c.primaryContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(color: c.outlineVariant),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  icon,
                                  color: item.isRead
                                      ? c.onSurfaceVariant
                                      : c.onPrimaryContainer,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        item.body,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(height: 1.7),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        '$date · $time',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: c.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: l.notificationsDelete,
                                  onPressed: () => _action(
                                    () => _inbox.deleteNotification(item.id),
                                  ),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: c.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ),
    );
  }
}
