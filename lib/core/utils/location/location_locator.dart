import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:zad_al_muslim/core/constants/shared_pref_keys.dart';
import 'package:zad_al_muslim/core/errors/failures.dart';
import 'package:zad_al_muslim/core/utils/log/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:adhan/adhan.dart';
import 'package:geocoding/geocoding.dart';
import 'package:zad_al_muslim/core/utils/network/network_info.dart';

abstract class LocationLocator {
  Future<Either<Failure, Position>> determinePosition();
  Future<void> saveLocationCoords(double lat, double long);
  Future<Position?> getLocationCoords();
  Future<void> saveAddress({
    required String country,
    required String locality,
    required String countryCode,
  });
  Future<Map<String, String?>> getAddress();
  Future<CalculationParameters> getCalculationParameters(
    double lat,
    double lng,
  );
  Future<void> clearLocationData();
}

class LocationLocatorImpl implements LocationLocator {
  final SharedPreferences sharedPreferences;
  LocationLocatorImpl(this.sharedPreferences);

  Future<Either<Failure, Position>>? _pendingPosition;
  int _locationGeneration = 0;

  @override
  Future<Either<Failure, Position>> determinePosition() {
    return _pendingPosition ??= _determinePosition().whenComplete(() {
      _pendingPosition = null;
    });
  }

  Future<Either<Failure, Position>> _determinePosition() async {
    final generation = _locationGeneration;
    final cached = await getLocationCoords();
    if (cached != null &&
        sharedPreferences.getBool('manual_location') == true) {
      return Right(cached);
    }
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return cached != null
            ? Right(cached)
            : Left(
                LocationFailure(
                  'خدمة الموقع معطلة. فعّلها أو حدد مدينتك يدويًا.',
                ),
              );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return cached != null
            ? Right(cached)
            : Left(
                LocationFailure(
                  'تعذر الوصول إلى الموقع. امنح الإذن أو حدد مدينتك يدويًا.',
                ),
              );
      }

      // A recent device fix avoids waiting for a new satellite fix indoors.
      try {
        final last = await Geolocator.getLastKnownPosition().timeout(
          const Duration(seconds: 2),
        );
        if (last != null && isUsableDevicePosition(last)) {
          return await _storePosition(last, generation);
        }
      } catch (_) {
        // Some devices have no last-known fix; request a new one below.
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 30),
        ),
      );
      return await _storePosition(position, generation);
    } catch (error) {
      AppLogger.logger.w('تعذر تحديث الموقع: $error');
      final fallback = await getLocationCoords();
      if (fallback != null) return Right(fallback);
      return Left(
        LocationFailure(
          error is TimeoutException
              ? 'لم يتمكن الهاتف من تحديد موقعك خلال المهلة. جرّب قرب نافذة أو حدد مدينتك يدويًا.'
              : 'تعذر تحديد الموقع. أعد المحاولة أو حدد مدينتك يدويًا.',
        ),
      );
    }
  }

  static bool isUsableDevicePosition(Position position) {
    final age = DateTime.now().difference(position.timestamp);
    return age >= Duration.zero &&
        age <= const Duration(hours: 24) &&
        position.accuracy.isFinite &&
        position.accuracy > 0 &&
        position.accuracy <= 2000 &&
        position.latitude.isFinite &&
        position.latitude.abs() <= 90 &&
        position.longitude.isFinite &&
        position.longitude.abs() <= 180;
  }

  Future<Either<Failure, Position>> _storePosition(
    Position position,
    int generation,
  ) async {
    if (generation != _locationGeneration) {
      final current = await getLocationCoords();
      return current != null
          ? Right(current)
          : Left(LocationFailure('تم إلغاء تحديث الموقع.'));
    }
    await saveLocationCoords(position.latitude, position.longitude);
    await sharedPreferences.setBool('is_location_deleted', false);
    return Right(position);
  }

  Future<void> saveManualLocation(
    double latitude,
    double longitude,
    String city,
  ) async {
    if (!latitude.isFinite ||
        latitude.abs() > 90 ||
        !longitude.isFinite ||
        longitude.abs() > 180) {
      throw ArgumentError('إحداثيات غير صالحة');
    }
    _locationGeneration++;
    await saveLocationCoords(latitude, longitude);
    await saveAddress(country: '', locality: city, countryCode: '');
    await sharedPreferences.setBool('manual_location', true);
    await sharedPreferences.setBool('is_location_deleted', false);
  }

  @override
  Future<void> saveLocationCoords(double lat, double long) async {
    final previousLat = sharedPreferences.getDouble(SharedPrefKeys.lat);
    final previousLong = sharedPreferences.getDouble(SharedPrefKeys.long);
    if (previousLat != null &&
        previousLong != null &&
        ((previousLat - lat).abs() > 0.01 ||
            (previousLong - long).abs() > 0.01)) {
      await sharedPreferences.remove(SharedPrefKeys.country);
      await sharedPreferences.remove(SharedPrefKeys.locality);
      await sharedPreferences.remove(SharedPrefKeys.countryCode);
    }
    await sharedPreferences.setDouble(SharedPrefKeys.lat, lat);
    await sharedPreferences.setDouble(SharedPrefKeys.long, long);
  }

  @override
  Future<Position?> getLocationCoords() async {
    final lat = sharedPreferences.getDouble(SharedPrefKeys.lat);
    final long = sharedPreferences.getDouble(SharedPrefKeys.long);

    if (lat != null && long != null) {
      return Position(
        latitude: lat,
        longitude: long,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );
    }
    return null;
  }

  @override
  Future<void> saveAddress({
    required String country,
    required String locality,
    required String countryCode,
  }) async {
    await sharedPreferences.setString(SharedPrefKeys.country, country);
    await sharedPreferences.setString(SharedPrefKeys.locality, locality);
    await sharedPreferences.setString(SharedPrefKeys.countryCode, countryCode);
  }

  @override
  Future<Map<String, String?>> getAddress() async {
    return {
      'country': sharedPreferences.getString(SharedPrefKeys.country),
      'locality': sharedPreferences.getString(SharedPrefKeys.locality),
      'countryCode': sharedPreferences.getString(SharedPrefKeys.countryCode),
    };
  }

  @override
  Future<CalculationParameters> getCalculationParameters(
    double lat,
    double lng,
  ) async {
    try {
      // 0. فحص الإعدادات اليدوية أولاً
      final int manualMethodIndex =
          sharedPreferences.getInt('calculation_method_key') ?? 0;
      final int manualMadhabIndex = sharedPreferences.getInt('madhab_key') ?? 0;

      CalculationParameters params;

      if (manualMethodIndex != 0) {
        // إذا اختار المستخدم طريقة يدوية
        switch (manualMethodIndex) {
          case 1:
            params = CalculationMethod.muslim_world_league.getParameters();
            break;
          case 2:
            params = CalculationMethod.umm_al_qura.getParameters();
            break;
          case 3:
            params = CalculationMethod.egyptian.getParameters();
            break;
          case 4:
            params = CalculationMethod.karachi.getParameters();
            break;
          case 5:
            params = CalculationMethod.turkey.getParameters();
            break;
          case 6:
            params = CalculationMethod.dubai.getParameters();
            break;
          case 7:
            params = CalculationMethod.moon_sighting_committee.getParameters();
            break; // corrected name
          case 8:
            params = CalculationMethod.north_america.getParameters();
            break;
          case 9:
            params = CalculationMethod.kuwait.getParameters();
            break;
          case 10:
            params = CalculationMethod.qatar.getParameters();
            break;
          case 11:
            params = CalculationMethod.singapore.getParameters();
            break;
          case 12:
            params = CalculationMethod.tehran.getParameters();
            break;
          default:
            params = CalculationMethod.muslim_world_league.getParameters();
        }
      } else {
        // المنطق التلقائي (بناءً على الدولة)
        final cached = await getAddress();
        String countryCode = cached['countryCode'] ?? '';

        if (countryCode.isEmpty) {
          try {
            final internetConnected = await NetworkInfo()
                .hasValidConnection()
                .timeout(const Duration(seconds: 3));
            if (internetConnected) {
              final placemarks = await placemarkFromCoordinates(
                lat,
                lng,
              ).timeout(const Duration(seconds: 5));
              if (placemarks.isNotEmpty) {
                final placemark = placemarks.first;
                countryCode = placemark.isoCountryCode ?? '';
                await saveAddress(
                  country: placemark.country ?? '',
                  locality: placemark.locality ?? '',
                  countryCode: countryCode,
                );
              }
            }
          } catch (e) {
            AppLogger.logger.e("فشل الحصول على العنوان من الإحداثيات: $e");
          }
        }

        switch (countryCode.toUpperCase()) {
          case 'SA':
            params = CalculationMethod.umm_al_qura.getParameters();
            break;
          case 'EG':
          case 'SD':
          case 'LY':
          case 'SY':
          case 'JO':
          case 'PS':
          case 'LB':
            params = CalculationMethod.egyptian.getParameters();
            break;
          case 'AE':
          case 'BH':
          case 'OM':
            params = CalculationMethod.dubai.getParameters();
            break;
          case 'KW':
            params = CalculationMethod.kuwait.getParameters();
            break;
          case 'QA':
            params = CalculationMethod.qatar.getParameters();
            break;
          case 'TR':
            params = CalculationMethod.turkey.getParameters();
            break;
          case 'PK':
          case 'AF':
          case 'IN':
          case 'BD':
            params = CalculationMethod.karachi.getParameters();
            params.madhab = Madhab.hanafi;
            break;
          case 'US':
          case 'CA':
          case 'MX':
            params = CalculationMethod.north_america.getParameters();
            break;
          case 'SG':
          case 'MY':
          case 'ID':
            params = CalculationMethod.singapore.getParameters();
            break;
          case 'IR':
          case 'IQ':
            params = CalculationMethod.tehran.getParameters();
            break;
          case 'RU':
          case 'UA':
            params = CalculationMethod.moon_sighting_committee
                .getParameters(); // corrected
            break;
          case 'MA':
          case 'DZ':
          case 'TN':
            params = CalculationParameters(fajrAngle: 19.0, ishaAngle: 17.0);
            break;
          default:
            params = CalculationMethod.muslim_world_league.getParameters();
        }
      }

      // تطبيق المذهب اليدوي إذا تم اختياره (إذا كان 1 يعني حنفي، وإذا كان 0 نتركه حسب الطريقة أو الافتراضي شافعي)
      if (manualMadhabIndex == 1) {
        params.madhab = Madhab.hanafi;
      } else if (manualMadhabIndex == 0 && manualMethodIndex != 0) {
        // إذا كان المذهب تلقائي والطريقة يدوية، نجعله شافعي كافتراضي (إلا لو كانت طريقة كراتشي يدوية ف dhan يتعامل معها)
        // لكن لضمان الوضوح:
        if (manualMethodIndex != 4) {
          // 4 is Karachi
          params.madhab = Madhab.shafi;
        }
      }

      params.highLatitudeRule = HighLatitudeRule.twilight_angle;

      return params;
    } catch (e) {
      return CalculationMethod.muslim_world_league.getParameters();
    }
  }

  @override
  Future<void> clearLocationData() async {
    _locationGeneration++;
    await sharedPreferences.remove('manual_location');
    await sharedPreferences.remove(SharedPrefKeys.lat);
    await sharedPreferences.remove(SharedPrefKeys.long);
    await sharedPreferences.remove(SharedPrefKeys.country);
    await sharedPreferences.remove(SharedPrefKeys.locality);
    await sharedPreferences.remove(SharedPrefKeys.countryCode);
    await sharedPreferences.setBool('is_location_deleted', true);
  }
}
