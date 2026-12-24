import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zad_al_muslim/core/extensions/color_ext.dart';
import 'package:zad_al_muslim/core/notification_sound/notification_sound_manager.dart';
import 'package:zad_al_muslim/features/adhan/data/reciter_catalog.dart';
import 'package:zad_al_muslim/features/adhan/services/adhan_settings.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/pray_times_provider.dart';
import 'package:zad_al_muslim/features/settings/presentation/providers/app_settings_provider.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../domain/usecases/schedule_notifications_usecase.dart';

// ignore: must_be_immutable
class PrayerNotificationSelectionDialog extends ConsumerStatefulWidget {
  final AdhanSettings? _settings;
  final PrayerNotificationAudioMode? _mode;
  String? reciterId;

  PrayerNotificationSelectionDialog({
    super.key,
    AdhanSettings? settings,
    PrayerNotificationAudioMode? mode,
    this.reciterId,
  }) : _settings = settings,
       _mode = mode;

  @override
  ConsumerState<PrayerNotificationSelectionDialog> createState() =>
      _PrayerNotificationSelectionDialogState();
}

class _PrayerNotificationSelectionDialogState
    extends ConsumerState<PrayerNotificationSelectionDialog> {
  bool _busy = false;

  Future<bool> _change(Future<void> Function() action) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) _invalidateProviders(ref);
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.notificationsError),
          ),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (widget._settings != null &&
        widget._mode != null &&
        widget.reciterId != null) {
      await widget._settings?.setMode(widget._mode!);
      await widget._settings?.setReciter(
        AdhanReciterCatalog.byId(widget.reciterId),
      );
      await sl<ScheduleNotificationsUseCase>()(force: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final appSettings = ref.watch(appSettingsProvider);
    final appSettingsNotifier = ref.read(appSettingsProvider.notifier);

    final isAdhanMode = widget._mode == PrayerNotificationAudioMode.adhan;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      title: Text(
        l.notificationsCustomize,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCheckboxTile(
              context,
              title: l.fajer,
              value: appSettings.fajrNotificationEnabled,
              onChanged: (val) async {
                await _change(appSettingsNotifier.toggleFajrNotification);
              },
            ),

            _buildCheckboxTile(
              context,
              title: l.prayerSunrise,
              value: appSettings.sunriseNotificationEnabled,
              onChanged: (val) async {
                await _change(appSettingsNotifier.toggleSunriseNotification);
              },
            ),

            _buildCheckboxTile(
              context,
              title: l.duhur,
              value: appSettings.dhuhrNotificationEnabled,
              onChanged: (val) async {
                await _change(appSettingsNotifier.toggleDhuhrNotification);
              },
            ),

            _buildCheckboxTile(
              context,
              title: l.asr,
              value: appSettings.asrNotificationEnabled,
              onChanged: (val) async {
                await _change(appSettingsNotifier.toggleAsrNotification);
              },
            ),

            _buildCheckboxTile(
              context,
              title: l.magrib,
              value: appSettings.maghribNotificationEnabled,
              onChanged: (val) async {
                await _change(appSettingsNotifier.toggleMaghribNotification);
              },
            ),

            _buildCheckboxTile(
              context,
              title: l.esha,
              value: appSettings.ishaNotificationEnabled,
              onChanged: (val) async {
                await _change(appSettingsNotifier.toggleIshaNotification);
              },
            ),

            if (isAdhanMode) ...[
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: widget.reciterId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l.notificationsReciter,
                  border: const OutlineInputBorder(),
                ),
                items: AdhanReciterCatalog.reciters
                    .map(
                      (reciter) => DropdownMenuItem<String>(
                        value: reciter.id,
                        child: Text(
                          reciter.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    widget.reciterId = value;
                  });
                },
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          style: ButtonStyle(
            foregroundColor: WidgetStatePropertyAll<Color>(
              context.color.onSurface,
            ),
          ),
          onPressed: _busy
              ? null
              : () async {
                  final success = await _change(_save);
                  if (success && context.mounted) Navigator.pop(context);
                },
          child: Text(
            l.homeClose,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxTile(
    BuildContext context, {
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return CheckboxListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      value: value,
      onChanged: _busy ? null : onChanged,
      activeColor: context.color.primary,
      contentPadding: EdgeInsets.zero,
      dense: true,
      visualDensity: const VisualDensity(horizontal: -2, vertical: -2),
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  void _invalidateProviders(WidgetRef ref) {
    ref.invalidate(todayPrayerTimesProvider);
    ref.invalidate(selectedDatePrayerTimesProvider);
  }
}
