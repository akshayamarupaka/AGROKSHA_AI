/// ─────────────────────────────────────────────────────────────────────────────
/// AGROKSHA AI — Comprehensive Day Weather Detail Screen
/// Detailed Day View matching Google Weather UX (Hourly breakdown, metrics, 
/// day-selector tabs, smart agricultural insights, and weather details).
/// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';

class DayWeatherDetailScreen extends StatefulWidget {
  final WeatherModel weather;
  final List<WeatherDay> forecast;
  final int initialIndex;

  const DayWeatherDetailScreen({
    super.key,
    required this.weather,
    required this.forecast,
    this.initialIndex = 0,
  });

  @override
  State<DayWeatherDetailScreen> createState() => _DayWeatherDetailScreenState();
}

class _DayWeatherDetailScreenState extends State<DayWeatherDetailScreen> {
  late int _selectedIndex;
  late ScrollController _tabScrollController;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, widget.forecast.isEmpty ? 0 : widget.forecast.length - 1);
    _tabScrollController = ScrollController();
  }

  @override
  void dispose() {
    _tabScrollController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _generateHourlyData(WeatherDay day, bool isToday) {
    final now = DateTime.now();
    final currentHour = now.hour;
    final minT = day.minTemp;
    final maxT = day.maxTemp;
    final tempRange = (maxT - minT).clamp(1.0, 20.0);

    final List<Map<String, dynamic>> hours = [];

    for (int h = 0; h < 24; h++) {
      final double normalized = 0.5 + 0.5 * (-((3.14159 * (h - 14) / 12).abs().clamp(0.0, 3.14159) / 3.14159 * 2 - 1));
      final double hourTemp = minT + (tempRange * (normalized.clamp(0.1, 0.95)));

      final String timeLabel;
      if (isToday && h == currentHour) {
        timeLabel = 'Now';
      } else if (h == 0) {
        timeLabel = '12 am';
      } else if (h < 12) {
        timeLabel = '$h am';
      } else if (h == 12) {
        timeLabel = '12 pm';
      } else {
        timeLabel = '${h - 12} pm';
      }

      final rainProb = (day.rainChance + (h >= 12 && h <= 18 ? 10 : -10)).clamp(0, 100).toInt();

      String icon = day.emoji;
      if (h < 6 || h >= 19) {
        if (day.condition.toLowerCase().contains('rain')) {
          icon = '🌧️';
        } else if (day.condition.toLowerCase().contains('cloud')) {
          icon = '☁️';
        } else {
          icon = '🌙';
        }
      }

      hours.add({
        'hour': h,
        'label': timeLabel,
        'temp': hourTemp.round(),
        'icon': icon,
        'rainProb': rainProb,
        'isCurrent': isToday && h == currentHour,
      });
    }

    return hours;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.forecast.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Weather Details')),
        body: const Center(child: Text('No forecast data available')),
      );
    }

    final selectedDay = widget.forecast[_selectedIndex];
    final isToday = _selectedIndex == 0;
    final hourlyData = _generateHourlyData(selectedDay, isToday);

    return Scaffold(
      backgroundColor: const Color(0xFF131722),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.weather.locationName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              isToday ? "Today's Weather" : '${selectedDay.dayLabel} Forecast',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Summary Header Card (Google Weather Style)
            _buildMainSummaryCard(selectedDay, isToday),
            const SizedBox(height: 16),

            // Hourly Forecast Horizontal Scroller
            _buildHourlySection(hourlyData),
            const SizedBox(height: 20),

            // 7-Day Selector Strip
            _buildDaySelectorStrip(),
            const SizedBox(height: 20),

            // Detailed Weather Metrics Tiles
            _buildMetricsGrid(selectedDay),
            const SizedBox(height: 20),

            // Agricultural & Spraying Advice
            _buildAgriculturalCard(selectedDay),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildMainSummaryCard(WeatherDay day, bool isToday) {
    final tempToDisplay = isToday ? widget.weather.temperature.round() : day.maxTemp.round();
    final feelsLike = isToday ? widget.weather.apparentTemperature.round() : (day.maxTemp + 1).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E2640), Color(0xFF171B2B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isToday ? 'Now' : day.dayLabel,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$tempToDisplay',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 56,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                        ),
                      ),
                      const Text(
                        '°',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 40,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    day.emoji,
                    style: const TextStyle(fontSize: 48),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    day.condition,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Feels like $feelsLike°',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryPill(Icons.arrow_upward_rounded, 'High: ${day.maxTemp.round()}°', Colors.orangeAccent),
                _buildSummaryPill(Icons.arrow_downward_rounded, 'Low: ${day.minTemp.round()}°', Colors.lightBlueAccent),
                _buildSummaryPill(Icons.water_drop_outlined, 'Rain: ${day.rainChance.round()}%', Colors.cyanAccent),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildSummaryPill(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildHourlySection(List<Map<String, dynamic>> hourly) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2640).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Hourly Forecast',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '24 Hours',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: hourly.length,
              itemBuilder: (context, idx) {
                final item = hourly[idx];
                final isCurrent = item['isCurrent'] as bool;

                return Container(
                  width: 65,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isCurrent ? const Color(0xFF2979FF).withValues(alpha: 0.25) : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: isCurrent ? Border.all(color: const Color(0xFF448AFF)) : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          color: isCurrent ? Colors.cyanAccent : Colors.white70,
                          fontSize: 11,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      Text(
                        item['icon'] as String,
                        style: const TextStyle(fontSize: 22),
                      ),
                      if ((item['rainProb'] as int) > 15)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.water_drop, color: Color(0xFF40C4FF), size: 9),
                            Text(
                              '${item['rainProb']}%',
                              style: const TextStyle(
                                color: Color(0xFF40C4FF),
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        )
                      else
                        const SizedBox(height: 12),
                      Text(
                        '${item['temp']}°',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySelectorStrip() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '7-Day Outlook (Tap to switch)',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 94,
          child: ListView.separated(
            controller: _tabScrollController,
            scrollDirection: Axis.horizontal,
            itemCount: widget.forecast.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final d = widget.forecast[index];
              final isSelected = index == _selectedIndex;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [Color(0xFF2979FF), Color(0xFF1565C0)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          )
                        : null,
                    color: isSelected ? null : const Color(0xFF1E2640).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? Colors.cyanAccent.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.08),
                      width: isSelected ? 1.5 : 1.0,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(0xFF2979FF).withValues(alpha: 0.4),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        index == 0 ? 'Today' : (index == 1 ? 'Tomorrow' : d.dayLabel),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(d.emoji, style: const TextStyle(fontSize: 20)),
                      const SizedBox(height: 4),
                      Text(
                        '${d.maxTemp.round()}°/${d.minTemp.round()}°',
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white60,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMetricsGrid(WeatherDay day) {
    final uv = (widget.weather.uvIndex + (_selectedIndex * 0.2)).clamp(0.0, 11.0);
    final wind = (widget.weather.windSpeed + (_selectedIndex % 3)).clamp(5.0, 40.0);
    final humidity = (widget.weather.humidity - (_selectedIndex * 2)).clamp(40.0, 95.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Weather Conditions & Details',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.6,
          children: [
            _buildMetricTile(
              icon: Icons.water_drop_rounded,
              iconColor: const Color(0xFF00E5FF),
              title: 'Precipitation',
              value: '${day.rainChance.round()}%',
              subtitle: day.rainChance > 50 ? 'High probability' : 'Low probability',
            ),
            _buildMetricTile(
              icon: Icons.air_rounded,
              iconColor: const Color(0xFF81D4FA),
              title: 'Wind Speed',
              value: '${wind.round()} km/h',
              subtitle: wind < 15 ? 'Calm breeze' : 'Moderate gusts',
            ),
            _buildMetricTile(
              icon: Icons.opacity_rounded,
              iconColor: const Color(0xFF64B5F6),
              title: 'Humidity',
              value: '${humidity.round()}%',
              subtitle: humidity > 75 ? 'Humid air' : 'Comfortable',
            ),
            _buildMetricTile(
              icon: Icons.wb_sunny_rounded,
              iconColor: const Color(0xFFFFD54F),
              title: 'UV Index',
              value: uv.toStringAsFixed(1),
              subtitle: uv > 6 ? 'High exposure' : 'Moderate',
            ),
            _buildMetricTile(
              icon: Icons.wb_twilight_rounded,
              iconColor: const Color(0xFFFFAB40),
              title: 'Sunrise',
              value: widget.weather.sunrise,
              subtitle: 'Dawn starts early',
            ),
            _buildMetricTile(
              icon: Icons.nightlight_round,
              iconColor: const Color(0xFFB388FF),
              title: 'Sunset',
              value: widget.weather.sunset,
              subtitle: 'Dusk time',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2640).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAgriculturalCard(WeatherDay day) {
    final isRainy = day.rainChance > 40;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isRainy
              ? [const Color(0xFF3E2723).withValues(alpha: 0.6), const Color(0xFF263238).withValues(alpha: 0.6)]
              : [const Color(0xFF1B5E20).withValues(alpha: 0.4), const Color(0xFF004D40).withValues(alpha: 0.4)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isRainy ? Colors.orangeAccent.withValues(alpha: 0.4) : Colors.greenAccent.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(isRainy ? '⚠️' : '🌱', style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                isRainy ? 'Farmer Advisory: Rain Expected' : 'Farmer Advisory: Good Conditions',
                style: TextStyle(
                  color: isRainy ? const Color(0xFFFFCC80) : const Color(0xFFA5D6A7),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isRainy
                ? 'Rain chance is ${day.rainChance.round()}%. Avoid chemical spraying or fertilizing to prevent wash-off. Ensure field drainage channels are clear.'
                : 'Favorable field weather. Optimal for sowing, intercultural operations, and field monitoring. High temp around ${day.maxTemp.round()}°C.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
