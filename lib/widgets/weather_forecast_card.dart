/// ─────────────────────────────────────────────────────────────────────────────
/// AGROKSHA AI — Weather Forecast Card Widget
/// Hyperlocal GPS weather display + Smart Farmer Advisories + 7-day forecast
/// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/app_provider.dart';
import '../services/voice_service.dart';
import '../screens/day_weather_detail_screen.dart';

class WeatherForecastCard extends StatelessWidget {
  final WeatherModel weather;
  final List<WeatherDay> forecast;
  final VoidCallback onRefresh;

  const WeatherForecastCard({
    super.key,
    required this.weather,
    required this.forecast,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final farmerCrop = provider.currentUser?.primaryCrop ?? 'Crop';
    final advisories = _generateSmartAdvisories(weather, farmerCrop);
    final diffMins = DateTime.now().difference(weather.lastUpdated).inMinutes;

    return Container(
      decoration: BoxDecoration(
        gradient: weather.isOffline
            ? const LinearGradient(colors: [Color(0xFF37474F), Color(0xFF263238)])
            : AppColors.skyGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── GPS Indicator & Offline Banner ──
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      weather.isGpsActive ? Icons.my_location_rounded : Icons.location_on_rounded,
                      color: weather.isGpsActive ? const Color(0xFF00E676) : Colors.white70,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      weather.isGpsActive ? 'Using Current GPS Location' : 'Saved Location',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                weather.isOffline ? '📡 Offline • $diffMins mins ago' : 'Updated ${diffMins == 0 ? 'just now' : '$diffMins m ago'}',
                style: TextStyle(
                  color: weather.isOffline ? const Color(0xFFFFB74D) : Colors.white60,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // ── Header: location + controls ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.location_on_rounded, color: Colors.white, size: 20),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '📍 ${weather.locationName}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
                    onPressed: () {
                      final voice = VoiceService();
                      final msg = voice.buildWeatherGreeting(weather, provider.language);
                      voice.speak(msg, language: provider.language, speed: provider.voiceSpeed);
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                    onPressed: () {
                      provider.fetchWeather();
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ── Main temperature + condition ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weather.conditionIcon,
                    style: const TextStyle(fontSize: 44),
                  ),
                  const SizedBox(height: 6),
                  RichText(
                    text: TextSpan(children: [
                      TextSpan(
                        text: weather.temperature.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                      const TextSpan(
                        text: '°C',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 20,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    weather.condition,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Feels like ${weather.apparentTemperature.toInt()}°',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Stats column with UV Index
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _StatRow(emoji: '💧', value: '${weather.humidity.toInt()}%', label: 'Humidity'),
                  const SizedBox(height: 8),
                  // 🌧️ SPECIAL HIGHLIGHTED RAIN PROBABILITY BOX
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [const Color(0xFF00B0FF).withValues(alpha: 0.35), const Color(0xFF2979FF).withValues(alpha: 0.35)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF40C4FF), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E5FF).withValues(alpha: 0.25),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: _StatRow(
                      emoji: '🌧️',
                      value: '${weather.rainChance.toInt()}%',
                      label: 'RAIN PROB',
                      isSpecialRain: true,
                    ),
                  ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                   .shimmer(duration: 2000.ms, color: Colors.cyanAccent.withValues(alpha: 0.3)),
                  const SizedBox(height: 8),
                  _StatRow(emoji: '🌬️', value: '${weather.windSpeed.toInt()} km/h', label: 'Wind Speed'),
                  const SizedBox(height: 8),
                  _StatRow(emoji: '☀️', value: weather.uvIndex.toStringAsFixed(1), label: 'UV Index'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ── SMART FARMER ADVISORIES ──
          const Text(
            '🌾 SMART FARMER ADVISORIES',
            style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0),
          ),
          const SizedBox(height: 8),
          Column(
            children: advisories.map((adv) => _buildAdvisoryTile(adv)).toList(),
          ),
          // ── 7-day Forecast carousel ──
          if (forecast.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(color: Colors.white24, height: 1),
            ),
            const Text(
              '7-Day Forecast',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: forecast.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) => ForecastDayTile(
                  day: forecast[index],
                  forecastIndex: index,
                  weather: weather,
                  forecast: forecast,
                ),
              ),
            ),
          ],
        ],
      ),
    )
        .animate()
        .fadeIn(delay: 200.ms, duration: 500.ms)
        .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic);
  }

  List<FarmerAdvisory> _generateSmartAdvisories(WeatherModel w, String crop) {
    final list = <FarmerAdvisory>[];

    // Spraying advice
    if (w.windSpeed < 15 && w.rainChance < 20) {
      list.add(FarmerAdvisory(
        title: '🟢 Safe to Spray',
        subtitle: 'Optimal calm wind (<15km/h) & low rain chance. Ideal for pesticide application on $crop.',
        status: 'safe',
        icon: '🌱',
      ));
    } else {
      list.add(FarmerAdvisory(
        title: '🔴 Delay Spraying',
        subtitle: 'High wind (${w.windSpeed.toInt()}km/h) or rain chance (${w.rainChance.toInt()}%). Chemical drift or wash-off risk high.',
        status: 'danger',
        icon: '⚠️',
      ));
    }

    // Disease risk advice
    if (w.humidity >= 80 && w.temperature >= 20 && w.temperature <= 32) {
      list.add(FarmerAdvisory(
        title: '⚠️ High Disease Risk',
        subtitle: 'High humidity (${w.humidity.toInt()}%) + warm temperatures favor fungal spores (e.g. Rice Blast / Powdery Mildew). Monitor fields closely.',
        status: 'warning',
        icon: '🦠',
      ));
    }

    // Irrigation advice
    if (w.temperature >= 32 && w.humidity < 45 && w.rainChance < 20) {
      list.add(FarmerAdvisory(
        title: '💧 Irrigation Recommended',
        subtitle: 'High evapotranspiration due to high temperature (${w.temperature.toInt()}°C) and dry air. Provide adequate watering to $crop.',
        status: 'info',
        icon: '💦',
      ));
    }

    // Extreme weather warnings
    if (w.temperature >= 38) {
      list.add(const FarmerAdvisory(
        title: '☀️ Heat Stress Warning',
        subtitle: 'Extreme temperatures (>38°C). Maintain soil moisture and avoid afternoon field work.',
        status: 'danger',
        icon: '🔥',
      ));
    }

    if (w.windSpeed >= 25) {
      list.add(const FarmerAdvisory(
        title: '💨 Strong Wind Warning',
        subtitle: 'Wind gusts over 25 km/h. Provide support stakes for tall crops or fruit trees.',
        status: 'warning',
        icon: '🍃',
      ));
    }

    return list;
  }

  Widget _buildAdvisoryTile(FarmerAdvisory adv) {
    Color bg;
    Color border;
    if (adv.status == 'safe') {
      bg = Colors.green.shade900.withValues(alpha: 0.4);
      border = Colors.green.shade400;
    } else if (adv.status == 'danger') {
      bg = Colors.red.shade900.withValues(alpha: 0.4);
      border = Colors.red.shade400;
    } else if (adv.status == 'warning') {
      bg = Colors.orange.shade900.withValues(alpha: 0.4);
      border = Colors.orange.shade400;
    } else {
      bg = Colors.blue.shade900.withValues(alpha: 0.4);
      border = Colors.blue.shade400;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(adv.icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(adv.title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(adv.subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 11, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;
  final bool isSpecialRain;

  const _StatRow({
    required this.emoji,
    required this.value,
    required this.label,
    this.isSpecialRain = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: TextStyle(fontSize: isSpecialRain ? 20 : 16)),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: isSpecialRain ? const Color(0xFFE0F7FA) : Colors.white,
                fontSize: isSpecialRain ? 15 : 13,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: isSpecialRain ? const Color(0xFF80DEEA) : Colors.white60,
                fontSize: isSpecialRain ? 10 : 10,
                fontWeight: isSpecialRain ? FontWeight.w800 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ForecastDayTile extends StatelessWidget {
  final WeatherDay day;
  final int forecastIndex;
  final WeatherModel? weather;
  final List<WeatherDay>? forecast;

  const ForecastDayTile({
    super.key,
    required this.day,
    this.forecastIndex = -1,
    this.weather,
    this.forecast,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          if (weather != null && forecast != null && forecast!.isNotEmpty) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DayWeatherDetailScreen(
                  weather: weather!,
                  forecast: forecast!,
                  initialIndex: forecastIndex >= 0 ? forecastIndex : 0,
                ),
              ),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                forecastIndex == 0 ? 'Today' : (forecastIndex == 1 ? 'Tomorrow' : day.dayLabel),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 6),
              Text(day.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 6),
              Text(
                '${day.maxTemp.toInt()}°/${day.minTemp.toInt()}°',
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
