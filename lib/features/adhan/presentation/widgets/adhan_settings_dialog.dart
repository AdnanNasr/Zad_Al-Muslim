import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/di/injection_container.dart';
import 'package:zad_al_muslim/core/notification_sound/notification_sound_manager.dart';
import 'package:zad_al_muslim/domain/usecases/schedule_notifications_usecase.dart';
import 'package:zad_al_muslim/features/adhan/data/reciter_catalog.dart';
import 'package:zad_al_muslim/features/adhan/services/adhan_settings.dart';

class AdhanSettingsDialog extends StatefulWidget {
  const AdhanSettingsDialog({super.key});

  @override
  State<AdhanSettingsDialog> createState() => _AdhanSettingsDialogState();
}

class _AdhanSettingsDialogState extends State<AdhanSettingsDialog> {
  late final AdhanSettings _settings;
  late PrayerNotificationAudioMode _mode;
  late String _reciterId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _settings = AdhanSettings(sl<SharedPreferences>());
    _mode = _settings.mode;
    _reciterId = _settings.reciter.id;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _settings.setMode(_mode);
      await _settings.setReciter(AdhanReciterCatalog.byId(_reciterId));
      await sl<ScheduleNotificationsUseCase>()(force: true);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.notificationsError),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(
        l.notificationsSounds,
        style: const TextStyle(fontFamily: 'Cairo'),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                l.notificationsAudioMode,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            RadioGroup<PrayerNotificationAudioMode>(
              groupValue: _mode,
              onChanged: (value) => setState(() => _mode = value!),
              child: Column(
                children: PrayerNotificationAudioMode.values
                    .map(
                      (mode) => RadioListTile<PrayerNotificationAudioMode>(
                        value: mode,
                        title: Text(switch (mode) {
                          PrayerNotificationAudioMode.adhan =>
                            l.notificationsAdhan,
                          PrayerNotificationAudioMode.notification =>
                            l.notificationsTone,
                          PrayerNotificationAudioMode.silentVibration =>
                            l.notificationsVibrate,
                        }, style: const TextStyle(fontFamily: 'Cairo')),
                      ),
                    )
                    .toList(),
              ),
            ),
            if (_mode == PrayerNotificationAudioMode.adhan) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _reciterId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.notificationsReciter),
                items: AdhanReciterCatalog.reciters
                    .map(
                      (reciter) => DropdownMenuItem(
                        value: reciter.id,
                        child: Text(
                          reciter.name,
                          style: const TextStyle(fontFamily: 'Cairo'),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _reciterId = value!),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.prayerCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(l.prayerSave),
        ),
      ],
    );
  }
}
