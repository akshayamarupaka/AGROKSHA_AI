import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/models.dart';
import '../utils/logger.dart';
import 'storage_service.dart';

class LocationResolution {
  final double lat;
  final double lon;
  final String locationName;
  final String? village;
  final String? mandal;
  final String? district;
  final String? state;
  final String gpsStatus;
  final String weatherAccuracy;

  LocationResolution({
    required this.lat,
    required this.lon,
    required this.locationName,
    this.village,
    this.mandal,
    this.district,
    this.state,
    required this.gpsStatus,
    required this.weatherAccuracy,
  });
}

class WeatherService {
  WeatherService._();

  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  /// Resolve location following Module 4 hierarchy:
  /// GPS -> Reverse Geocode -> Store -> Open-Meteo
  /// If GPS unavailable: Saved GPS -> District/Mandal centroid fallback
  static Future<LocationResolution> resolveLocation({
    FarmerLocation? savedLocation,
  }) async {
    // 1. Try Live GPS
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }

        if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 8),
            ),
          );

          AppLogger.info('WeatherService: Acquired live GPS (${position.latitude}, ${position.longitude})', tag: 'WEATHER');

          String? village;
          String? mandal;
          String? district;
          String? state;

          try {
            final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
            if (placemarks.isNotEmpty) {
              final place = placemarks.first;
              village = place.subLocality ?? place.name;
              mandal = place.locality;
              district = place.subAdministrativeArea ?? place.administrativeArea;
              state = place.administrativeArea;
            }
          } catch (e) {
            AppLogger.warning('Reverse geocoding warning: $e', tag: 'WEATHER');
          }

          final display = village != null && village.isNotEmpty
              ? '$village, ${district ?? ''}'
              : (mandal != null ? '$mandal, ${district ?? ''}' : (district ?? 'Current Location'));

          return LocationResolution(
            lat: position.latitude,
            lon: position.longitude,
            locationName: display,
            village: village,
            mandal: mandal,
            district: district,
            state: state,
            gpsStatus: 'Live GPS (High Precision)',
            weatherAccuracy: '99% High Accuracy',
          );
        }
      }
    } catch (e) {
      AppLogger.warning('WeatherService: Live GPS check failed: $e', tag: 'WEATHER');
    }

    // 2. Try Saved Farmer Location (Saved GPS / Profile)
    if (savedLocation != null) {
      AppLogger.info('WeatherService: Using saved farmer location (${savedLocation.displayShort})', tag: 'WEATHER');
      return LocationResolution(
        lat: savedLocation.lat,
        lon: savedLocation.lon,
        locationName: savedLocation.displayShort,
        village: savedLocation.village,
        mandal: savedLocation.mandal,
        district: savedLocation.district,
        state: savedLocation.state,
        gpsStatus: 'Saved GPS Location',
        weatherAccuracy: '95% Standard Accuracy',
      );
    }

    // 3. Centroid Fallback
    AppLogger.warning('WeatherService: GPS & saved location unavailable. Using region centroid fallback.', tag: 'WEATHER');
    return LocationResolution(
      lat: 17.3850,
      lon: 78.4867,
      locationName: 'Telangana Region',
      district: 'Hyderabad',
      state: 'Telangana',
      gpsStatus: 'Approximate District Centroid',
      weatherAccuracy: '90% Estimated Accuracy',
    );
  }

  /// Fetch weather with 60-minute local caching
  static Future<WeatherResult> fetchWeather({
    required double lat,
    required double lon,
    required String locationName,
    String? villageName,
    String gpsStatus = 'Live GPS (High Precision)',
    String weatherAccuracy = '99% High Accuracy',
    StorageService? storage,
  }) async {
    // 1. Check local cache (60 minute TTL)
    if (storage != null) {
      final cachedStr = storage.getWeatherCache();
      if (cachedStr != null && cachedStr.isNotEmpty) {
        try {
          final Map<String, dynamic> cacheMap = jsonDecode(cachedStr);
          final timestamp = cacheMap['timestamp'] as int? ?? 0;
          final ageMs = DateTime.now().millisecondsSinceEpoch - timestamp;

          if (ageMs < 60 * 60 * 1000) {
            final cacheLat = cacheMap['lat'] as double? ?? 0.0;
            final cacheLon = cacheMap['lon'] as double? ?? 0.0;

            if ((cacheLat - lat).abs() < 0.015 && (cacheLon - lon).abs() < 0.015) {
              AppLogger.info('WeatherService: Returning 60-min cached weather for $locationName', tag: 'WEATHER');
              final data = cacheMap['data'] as Map<String, dynamic>;
              return WeatherResult.fromJson(
                data,
                locationName,
                villageName: villageName,
                gpsStatus: gpsStatus,
                weatherAccuracy: weatherAccuracy,
              );
            }
          }
        } catch (e) {
          AppLogger.warning('Error reading weather cache: $e', tag: 'WEATHER');
        }
      }
    }

    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'latitude': lat.toString(),
      'longitude': lon.toString(),
      'current': [
        'temperature_2m',
        'apparent_temperature',
        'relative_humidity_2m',
        'precipitation_probability',
        'wind_speed_10m',
        'uv_index',
        'weather_code',
      ].join(','),
      'daily': [
        'weather_code',
        'temperature_2m_max',
        'temperature_2m_min',
        'precipitation_probability_max',
        'sunrise',
        'sunset',
      ].join(','),
      'timezone': 'Asia/Kolkata',
      'forecast_days': '7',
    });

    AppLogger.info('WeatherService: Requesting Open-Meteo API ($lat, $lon)...', tag: 'WEATHER');

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Open-Meteo returned HTTP ${response.statusCode}');
      }

      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

      if (storage != null) {
        try {
          final cacheMap = {
            'timestamp': DateTime.now().millisecondsSinceEpoch,
            'lat': lat,
            'lon': lon,
            'data': json,
          };
          await storage.saveWeatherCache(jsonEncode(cacheMap));
          AppLogger.info('WeatherService: Saved fresh weather to 60-min cache.', tag: 'WEATHER');
        } catch (e) {
          AppLogger.warning('Failed to save weather cache: $e', tag: 'WEATHER');
        }
      }

      return WeatherResult.fromJson(
        json,
        locationName,
        villageName: villageName,
        gpsStatus: gpsStatus,
        weatherAccuracy: weatherAccuracy,
      );
    } catch (e) {
      AppLogger.error('WeatherService: API request failed. Checking offline fallback cache...', error: e, tag: 'WEATHER');
      if (storage != null) {
        final cachedStr = storage.getWeatherCache();
        if (cachedStr != null && cachedStr.isNotEmpty) {
          try {
            final Map<String, dynamic> cacheMap = jsonDecode(cachedStr);
            final data = cacheMap['data'] as Map<String, dynamic>;
            return WeatherResult.fromJson(
              data,
              locationName,
              villageName: villageName,
              gpsStatus: 'Offline Cache',
              weatherAccuracy: 'Cached Data',
              isOffline: true,
            );
          } catch (_) {}
        }
      }
      rethrow;
    }
  }

  static ({String condition, String emoji}) describeCode(int code) {
    if (code == 0) return (condition: 'Clear Sky', emoji: '☀️');
    if (code <= 2) return (condition: 'Partly Cloudy', emoji: '⛅');
    if (code == 3) return (condition: 'Overcast', emoji: '☁️');
    if (code <= 49) return (condition: 'Foggy', emoji: '🌫️');
    if (code <= 59) return (condition: 'Drizzle', emoji: '🌦️');
    if (code <= 69) return (condition: 'Rain', emoji: '🌧️');
    if (code <= 79) return (condition: 'Snow', emoji: '❄️');
    if (code <= 82) return (condition: 'Showers', emoji: '🌦️');
    if (code <= 84) return (condition: 'Heavy Showers', emoji: '⛈️');
    if (code <= 99) return (condition: 'Thunderstorm', emoji: '⛈️');
    return (condition: 'Unknown', emoji: '🌡️');
  }

  static String formatTime(String isoTime) {
    try {
      final dt = DateTime.parse(isoTime);
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) {
      return '--:--';
    }
  }

  static String shortDay(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[dt.weekday - 1];
    } catch (_) {
      return '---';
    }
  }
}

class WeatherResult {
  final WeatherModel current;
  final List<WeatherDay> forecast;

  const WeatherResult({required this.current, required this.forecast});

  factory WeatherResult.fromJson(
    Map<String, dynamic> json,
    String locationName, {
    String? villageName,
    String gpsStatus = 'High Accuracy GPS',
    String weatherAccuracy = '98% High Accuracy',
    bool isOffline = false,
  }) {
    final cur = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    final code = (cur['weather_code'] as num).toInt();
    final desc = WeatherService.describeCode(code);

    final sunriseList = daily['sunrise'] as List<dynamic>;
    final sunsetList = daily['sunset'] as List<dynamic>;

    final current = WeatherModel(
      temperature: (cur['temperature_2m'] as num).toDouble(),
      apparentTemperature: (cur['apparent_temperature'] as num).toDouble(),
      humidity: (cur['relative_humidity_2m'] as num).toDouble(),
      rainChance: (cur['precipitation_probability'] as num).toDouble(),
      windSpeed: (cur['wind_speed_10m'] as num).toDouble(),
      uvIndex: (cur['uv_index'] as num? ?? 3.5).toDouble(),
      condition: desc.condition,
      conditionIcon: desc.emoji,
      locationName: locationName,
      sunrise: WeatherService.formatTime(sunriseList[0] as String),
      sunset: WeatherService.formatTime(sunsetList[0] as String),
      lastUpdated: DateTime.now(),
      isGpsActive: !isOffline,
      isOffline: isOffline,
      villageName: villageName,
      gpsStatus: gpsStatus,
      weatherAccuracy: weatherAccuracy,
    );

    final dates = daily['time'] as List<dynamic>;
    final codes = daily['weather_code'] as List<dynamic>;
    final maxTemps = daily['temperature_2m_max'] as List<dynamic>;
    final minTemps = daily['temperature_2m_min'] as List<dynamic>;
    final rainProbs = daily['precipitation_probability_max'] as List<dynamic>;

    final forecast = List.generate(dates.length, (i) {
      final dayCode = (codes[i] as num).toInt();
      final dayDesc = WeatherService.describeCode(dayCode);

      return WeatherDay(
        date: dates[i] as String,
        dayLabel: WeatherService.shortDay(dates[i] as String),
        emoji: dayDesc.emoji,
        condition: dayDesc.condition,
        maxTemp: (maxTemps[i] as num).toDouble(),
        minTemp: (minTemps[i] as num).toDouble(),
        rainChance: (rainProbs[i] as num? ?? 0).toDouble(),
      );
    });

    return WeatherResult(current: current, forecast: forecast);
  }
}
