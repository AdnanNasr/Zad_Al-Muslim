import 'features/ramadan/ramadan_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:zad_al_muslim/core/di/injection_container.dart' as di;
import 'package:zad_al_muslim/core/utils/notifications/notification_service.dart';
import 'package:zad_al_muslim/core/notification_sound/notification_sound_manager.dart';
import 'package:zad_al_muslim/infrastructure/repositories/notification_scheduler_impl.dart';
import 'package:zad_al_muslim/infrastructure/lifecycle/app_lifecycle_observer.dart';
import 'package:zad_al_muslim/features/quran/domain/services/quran_search_indexer.dart';

// Imports needed for initializeAppData
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:zad_al_muslim/features/hadith/data/models/hadith_model.dart';
import 'package:zad_al_muslim/features/hadith/data/repositories/insert_hadith.dart';
import 'package:zad_al_muslim/features/quran/data/repositories/insert_quran_pages.dart';
import 'package:zad_al_muslim/features/tafsser/data/repositories/insert_tafsser.dart';
import 'package:zad_al_muslim/features/adkar/data/repositories/insert_adkar_to_isar.dart';
import 'package:zad_al_muslim/core/utils/location/location_locator.dart';
import 'package:zad_al_muslim/core/common/providers/user_position_provider.dart';
import 'package:zad_al_muslim/core/utils/location/providers/location_status_provider.dart';
import 'package:zad_al_muslim/core/constants/enums/my_enums.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:zad_al_muslim/domain/usecases/recalculate_and_schedule_usecase.dart';
import 'package:zad_al_muslim/domain/entities/location.dart' as domain_loc;
import 'package:zad_al_muslim/core/utils/log/app_logger.dart';
import 'package:zad_al_muslim/core/utils/notifications/notification_inbox_service.dart';
import 'package:zad_al_muslim/features/pray_time/presentation/providers/pray_times_provider.dart';

class AppBootstrap {
  /// ─────────────────────────────────────────────────────────────────
  /// [init] — العمليات التي يجب أن تكتمل قبل runApp()
  /// قاعدة: يُضاف هنا فقط ما يمنع ظهور الشاشة الأولى بدونه.
  /// ─────────────────────────────────────────────────────────────────
  static Future<void> init() async {
    // Timezone: ضروري لحساب مواقيت الصلاة والإشعارات
    tz.initializeTimeZones();

    // DI: ضروري لكل الـ services الأخرى
    await di.init();
  }

  /// ─────────────────────────────────────────────────────────────────
  /// [initCriticalData] — تهيئة البيانات الأساسية (DB) قبل runApp()
  /// يعمل فقط عند أول تثبيت للتطبيق (DB فارغة).
  /// ─────────────────────────────────────────────────────────────────
  static Future<void> initCriticalData() async {
    try {
      final isar = di.sl<Isar>();
      final hadithCount = await isar.hadiths.count();

      if (hadithCount == 0) {
        // أول تشغيل: لا مفر من إدخال البيانات قبل runApp
        await insertQuranPagesToIsar();
        await insertHadithToIsar();
        await loadTafsserFromAssest();
        await insertAdkarToIsar();
      }
    } catch (e) {
      AppLogger.logger.e('خطأ في initCriticalData: $e');
    }
  }

  /// ─────────────────────────────────────────────────────────────────
  /// [initDeferred] — عمليات مؤجلة تعمل بعد ظهور الـ UI
  /// استدعِها عبر: unawaited(AppBootstrap.initDeferred(container))
  /// ─────────────────────────────────────────────────────────────────
  static Future<void> initDeferred(ProviderContainer container) async {
    // Lifecycle handling must survive audio/notification initialization failures.
    WidgetsBinding.instance.addObserver(di.sl<AppLifecycleObserver>());
    try {
      // 2. Notifications: تُهيأ في الخلفية بعد ظهور الشاشة
      await NotificationService.init();
      await di.sl<NotificationInboxService>().init();
      await NotificationSoundManager.ensureChannels(NotificationService.plugin);
      await di.sl<NotificationSchedulerImpl>().init();
      container.read(ramadanNotificationsReadyProvider.notifier).state = true;

      // 1. Audio background — يُحتاج فقط عند بدء تشغيل صوت
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.ryanheise.bg_demo.channel.audio',
        androidNotificationChannelName: 'زاد المسلم - تشغيل الصوت',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        androidResumeOnClick: true,
      );

      // 4. Quran Search Index — ثقيل (6236 آية) لكنه يعمل في isolate منفصل
      //    بدأنا بـ unawaited لأنه لا يؤثر على الـ UI
      QuranSearchIndexer.initialize();

      // Scheduling uses initialized notification plugins and must not block Splash.
      await initCachedLocationAndPrayers(container);
    } catch (e) {
      AppLogger.logger.e('خطأ في initDeferred: $e');
    }
  }

  /// ─────────────────────────────────────────────────────────────────
  /// منطق الموقع ومواقيت الصلاة (مُستخرج لوضوح الكود)
  /// ─────────────────────────────────────────────────────────────────
  /// يحدد الموقع ثم يحسب المواقيت ويحفظها قبل عرض الصفحة الرئيسية.
  /// يعيد null عند النجاح، ورسالة مناسبة عند التعذر.
  static Future<String?> initLocationAndPrayers({
    required ProviderContainer container,
    required BuildContext context,
  }) async {
    final locationLocator = di.sl<LocationLocatorImpl>();
    final cachedPos = await locationLocator.getLocationCoords();

    if (cachedPos != null) {
      container.read(userPositionProvider.notifier).state = cachedPos;
      await _calculatePrayers(cachedPos.latitude, cachedPos.longitude);
      _refreshPrayerProviders(container);
      return null;
    }

    final pos = await locationLocator.determinePosition();
    String? error;
    await pos.fold(
      (failure) async {
        error = failure.message;
        container.read(locationStatusProvider.notifier).setStatus({
          LocationMessage.error: failure.message,
        });
      },
      (position) async {
        container.read(userPositionProvider.notifier).state = position;
        await _calculatePrayers(position.latitude, position.longitude);
        _refreshPrayerProviders(container);
        container.read(locationStatusProvider.notifier).setStatus({
          LocationMessage.locationAllowed: 'تم تحديد الموقع',
        });
      },
    );
    return error;
  }

  /// يحدّث المواقيت من الموقع المحفوظ بعد إظهار الواجهة وتهيئة الإشعارات.
  /// لا يطلب أي إذن جديد، ويعيد true عند وجود موقع محفوظ.
  static Future<bool> initCachedLocationAndPrayers(
    ProviderContainer container,
  ) async {
    final hasCachedLocation = await restoreCachedLocation(container);
    if (!hasCachedLocation) return false;
    final cachedPosition = container.read(userPositionProvider)!;
    try {
      await _calculatePrayers(
        cachedPosition.latitude,
        cachedPosition.longitude,
      );
      _refreshPrayerProviders(container);
    } catch (error, stackTrace) {
      AppLogger.logger.e(
        'تعذر تحديث مواقيت الصلاة من الموقع المحفوظ: $error',
        stackTrace: stackTrace,
      );
    }
    return true;
  }

  /// Reads local coordinates only; never waits for GPS, networking or scheduling.
  static Future<bool> restoreCachedLocation(ProviderContainer container) async {
    final cachedPosition = await di
        .sl<LocationLocatorImpl>()
        .getLocationCoords();
    if (cachedPosition == null) return false;

    container.read(userPositionProvider.notifier).state = cachedPosition;
    return true;
  }

  static void _refreshPrayerProviders(ProviderContainer container) {
    container.invalidate(todayPrayerTimesProvider);
    container.invalidate(selectedDatePrayerTimesProvider);
  }

  static Future<void> _calculatePrayers(
    double latitude,
    double longitude,
  ) async {
    final tzName = (await FlutterTimezone.getLocalTimezone()).identifier;
    await di.sl<RecalculateAndScheduleUseCase>()(
      domain_loc.Location(
        latitude: latitude,
        longitude: longitude,
        timezone: tzName,
      ),
    );
  }
}
