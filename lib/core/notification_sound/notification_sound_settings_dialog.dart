import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';

import 'notification_sound_manager.dart';

class NotificationSoundSettingsDialog extends StatelessWidget {
  const NotificationSoundSettingsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final mode = NotificationSoundManager.prayerAudioMode(
      sl<SharedPreferences>(),
    );
    final entries =
        <({NotificationSoundChannel channel, String title, String subtitle})>[
          (
            channel: NotificationSoundManager.prayerChannelFor(mode),
            title: l.pray_times,
            subtitle: switch (mode) {
              PrayerNotificationAudioMode.adhan => l.notificationsAdhan,
              PrayerNotificationAudioMode.silentVibration =>
                l.notificationsVibrate,
              PrayerNotificationAudioMode.notification => l.notificationsTone,
            },
          ),
          (
            channel: NotificationSoundManager.quranReading,
            title: l.notificationsQuran,
            subtitle: l.notificationsSoundsHint,
          ),
          (
            channel: NotificationSoundManager.morningAdkar,
            title: l.notificationsMorning,
            subtitle: l.notificationsSoundsHint,
          ),
          (
            channel: NotificationSoundManager.eveningAdkar,
            title: l.notificationsEvening,
            subtitle: l.notificationsSoundsHint,
          ),
        ];

    return AlertDialog(
      title: Text(
        l.notificationsSoundChannels,
        style: const TextStyle(fontFamily: 'Cairo'),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              l.notificationsSoundsHint,
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
            const SizedBox(height: 8),
            ...entries.map(
              (entry) => ListTile(
                title: Text(
                  entry.title,
                  style: const TextStyle(fontFamily: 'Cairo'),
                ),
                subtitle: Text(
                  entry.subtitle,
                  style: const TextStyle(fontFamily: 'Cairo'),
                ),
                trailing: const Icon(Icons.open_in_new_rounded),
                onTap: () =>
                    NotificationSoundManager.openChannelNotificationSettings(
                      entry.channel,
                    ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: NotificationSoundManager.openAppNotificationSettings,
          child: Text(l.notificationsSystemSettings),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.homeClose),
        ),
      ],
    );
  }
}
