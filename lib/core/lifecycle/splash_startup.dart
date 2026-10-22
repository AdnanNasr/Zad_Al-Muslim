import 'package:zad_al_muslim/core/utils/log/app_logger.dart';

/// Called after the first frame. Permission prompts and background work must
/// never keep the native splash visible, even if a platform call never returns.
Future<void> finishSplashStartup({
  required void Function() removeSplash,
  required Future<void> Function() initializeLocation,
}) async {
  removeSplash();
  try {
    await initializeLocation();
  } catch (error, stackTrace) {
    AppLogger.logger.e(
      'تعذر إكمال تهيئة الموقع بعد إظهار التطبيق: $error',
      stackTrace: stackTrace,
    );
  }
}
