import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/supabase_service.dart';

class CommunityCropHealthMap extends StatefulWidget {
  const CommunityCropHealthMap({super.key});

  @override
  State<CommunityCropHealthMap> createState() => _CommunityCropHealthMapState();
}

class _CommunityCropHealthMapState extends State<CommunityCropHealthMap> {
  bool _isLoading = true;
  String _selectedCrop = 'All';
  String _selectedDisease = 'All';
  String _selectedState = 'All';
  String _selectedTimeRange = 'Last 30 Days'; // 'Last 7 Days', 'Last 30 Days', 'All Time'

  List<String> _crops = ['All'];
  List<String> _diseases = ['All'];
  List<String> _states = ['All'];

  // Map of district name -> representative LatLng coordinates (focused on Telangana & South India)
  static const Map<String, LatLng> _districtCoordinates = {
    'Warangal': LatLng(18.0000, 79.5800),
    'Karimnagar': LatLng(18.4386, 79.1288),
    'Yadadri Bhuvanagiri': LatLng(17.5106, 78.8950),
    'Nalgonda': LatLng(17.0575, 79.2684),
    'Khammam': LatLng(17.2473, 80.1514),
    'Adilabad': LatLng(19.6641, 78.5320),
    'Hyderabad': LatLng(17.3850, 78.4867),
    'Medak': LatLng(18.0450, 78.2630),
    'Nizamabad': LatLng(18.6725, 78.0941),
    'Mahabubnagar': LatLng(16.7330, 77.9830),
    'Ranga Reddy': LatLng(17.2146, 78.1402),
    'Suryapet': LatLng(17.1350, 79.6200),
    'Jagtial': LatLng(18.7900, 78.9100),
    'Peddapalli': LatLng(18.6100, 79.3800),
    'Mancherial': LatLng(18.8700, 79.4300),
    'Mulugu': LatLng(18.1900, 80.1700),
    'Jangaon': LatLng(17.7200, 79.1600),
    'Hanamkonda': LatLng(18.0100, 79.5600),
    'Bhadradri Kothagudem': LatLng(17.5500, 80.6300),
    'Wanaparthy': LatLng(16.3600, 78.0600),
    'Nagarkurnool': LatLng(16.4800, 78.3300),
    'Jogulamba Gadwal': LatLng(16.1800, 77.8000),
    'Siddipet': LatLng(18.1000, 78.8500),
    'Sangareddy': LatLng(17.6100, 78.0800),
    'Kamareddy': LatLng(18.3100, 78.3400),
    'Rajanna Sircilla': LatLng(18.3800, 78.8300),
    'Nirmal': LatLng(19.0900, 78.3400),
    'Komaram Bheem': LatLng(19.3600, 79.2700),
  };

  // Aggregated data points
  List<_HotspotPoint> _allHotspots = [];
  List<_HotspotPoint> _filteredHotspots = [];

  @override
  void initState() {
    super.initState();
    _loadMapData();
  }

  Future<void> _loadMapData() async {
    setState(() => _isLoading = true);
    try {
      final List<_HotspotPoint> points = [];

      // ── Source 1: AI Diagnosis History ──
      final diagRes = await SupabaseService.client
          .from('diagnosis_history')
          .select('crop_name, disease_name, created_at, farmers:user_id(district, state)');

      if (diagRes != null) {
        for (final item in diagRes as List<dynamic>) {
          final farmers = item['farmers'] as Map<String, dynamic>?;
          final district = farmers?['district']?.toString();
          final state = farmers?['state']?.toString();
          if (district != null && district.isNotEmpty) {
            points.add(_HotspotPoint(
              crop: item['crop_name']?.toString() ?? 'Paddy',
              disease: item['disease_name']?.toString() ?? 'Unknown',
              district: district,
              state: state ?? 'Telangana',
              createdAt: DateTime.tryParse(item['created_at']?.toString() ?? '') ?? DateTime.now(),
              sourcePriority: 1, // AI Diagnosis
            ));
          }
        }
      }

      // ── Source 2 & 3: Community Discussions & Expert Reports ──
      final postsRes = await SupabaseService.client
          .from('community_posts')
          .select('crop, title, question_text, created_at, district, state, farmers:user_id(role)');

      if (postsRes != null) {
        for (final item in postsRes as List<dynamic>) {
          final district = item['district']?.toString();
          final state = item['state']?.toString();
          final farmers = item['farmers'] as Map<String, dynamic>?;
          final role = farmers?['role']?.toString() ?? 'farmer';

          if (district != null && district.isNotEmpty) {
            points.add(_HotspotPoint(
              crop: item['crop']?.toString() ?? 'Paddy',
              disease: item['title']?.toString() ?? 'Unknown',
              district: district,
              state: state ?? 'Telangana',
              createdAt: DateTime.tryParse(item['created_at']?.toString() ?? '') ?? DateTime.now(),
              sourcePriority: (role == 'expert' || role == 'admin') ? 2 : 3, // Expert or General
            ));
          }
        }
      }

      // Extract filter options
      final crops = {'All'};
      final diseases = {'All'};
      final states = {'All'};

      for (final p in points) {
        if (p.crop.isNotEmpty) crops.add(p.crop);
        if (p.disease.isNotEmpty && p.disease != 'Healthy') diseases.add(p.disease);
        if (p.state.isNotEmpty) states.add(p.state);
      }

      setState(() {
        _allHotspots = points;
        _crops = crops.toList();
        _diseases = diseases.toList();
        _states = states.toList();
        _isLoading = false;
      });

      _applyFilters();
    } catch (e) {
      debugPrint('Error loading crop health map data: $e');
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    final now = DateTime.now();
    List<_HotspotPoint> temp = _allHotspots;

    // Filter by Crop
    if (_selectedCrop != 'All') {
      temp = temp.where((p) => p.crop == _selectedCrop).toList();
    }

    // Filter by Disease
    if (_selectedDisease != 'All') {
      temp = temp.where((p) => p.disease == _selectedDisease).toList();
    }

    // Filter by State
    if (_selectedState != 'All') {
      temp = temp.where((p) => p.state == _selectedState).toList();
    }

    // Filter by Date Range
    if (_selectedTimeRange == 'Last 7 Days') {
      temp = temp.where((p) => now.difference(p.createdAt).inDays <= 7).toList();
    } else if (_selectedTimeRange == 'Last 30 Days') {
      temp = temp.where((p) => now.difference(p.createdAt).inDays <= 30).toList();
    }

    setState(() {
      _filteredHotspots = temp;
    });
  }

  // Calculate severity color for a district
  // 🟢 Healthy: <= 2 reports
  // 🟡 Moderate: 3 - 5 reports
  // 🔴 High Severity: >= 6 reports
  Color _getSeverityColor(int count) {
    if (count <= 2) return Colors.green.withOpacity(0.65);
    if (count <= 5) return Colors.orange.withOpacity(0.7);
    return Colors.red.withOpacity(0.75);
  }

  @override
  Widget build(BuildContext context) {
    // Group filtered hotspots by District to count cases
    final Map<String, List<_HotspotPoint>> grouped = {};
    for (final p in _filteredHotspots) {
      grouped.putIfAbsent(p.district, () => []).add(p);
    }

    // Build markers
    final List<Marker> markers = [];
    grouped.forEach((district, list) {
      final coord = _districtCoordinates[district] ?? LatLng(17.3850 + (grouped.length % 5) * 0.05, 78.4867 + (grouped.length % 5) * 0.05); // Fallback offset Hyderabad
      markers.add(
        Marker(
          point: coord,
          width: 90,
          height: 90,
          child: GestureDetector(
            onTap: () => _showDistrictDetails(district, list),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: _getSeverityColor(list.length),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6, spreadRadius: 2),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      district,
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      '${list.length} cases',
                      style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Crop Health Map', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1B6E3D),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadMapData,
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B6E3D)))
          : Column(
              children: [
                _buildFilterPanel(),
                Expanded(
                  child: Stack(
                    children: [
                      FlutterMap(
                        options: const MapOptions(
                          initialCenter: LatLng(17.9786, 79.5988), // Center Warangal/Telangana
                          initialZoom: 7.5,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                            subdomains: const ['a', 'b', 'c'],
                          ),
                          MarkerLayer(markers: markers),
                        ],
                      ),
                      _buildSeverityLegend(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilterPanel() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildDropdownFilter('Crop', _selectedCrop, _crops, (val) {
                  setState(() => _selectedCrop = val!);
                  _applyFilters();
                }),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdownFilter('Disease', _selectedDisease, _diseases, (val) {
                  setState(() => _selectedDisease = val!);
                  _applyFilters();
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildDropdownFilter('State', _selectedState, _states, (val) {
                  setState(() => _selectedState = val!);
                  _applyFilters();
                }),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdownFilter('Time', _selectedTimeRange, ['Last 7 Days', 'Last 30 Days', 'All Time'], (val) {
                  setState(() => _selectedTimeRange = val!);
                  _applyFilters();
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownFilter(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6F3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text(label),
          onChanged: onChanged,
          items: items.map((e) {
            return DropdownMenuItem<String>(
              value: e,
              child: Text(e, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSeverityLegend() {
    return Positioned(
      bottom: 24,
      left: 16,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
        color: Colors.white.withOpacity(0.95),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Disease Hotspots', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 8),
              _buildLegendItem(Colors.green, '🟢 Healthy (<=2 cases)'),
              _buildLegendItem(Colors.orange, '🟡 Moderate (3-5 cases)'),
              _buildLegendItem(Colors.red, '🔴 High Severity (>=6 cases)'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color.withOpacity(0.7), shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showDistrictDetails(String district, List<_HotspotPoint> list) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'District Report: $district',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1B6E3D)),
              ),
              Text(
                'Total disease reports: ${list.length}',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const Divider(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, idx) {
                    final item = list[idx];
                    IconData icon = Icons.science_rounded;
                    if (item.sourcePriority == 2) icon = Icons.verified_user_rounded;
                    if (item.sourcePriority == 3) icon = Icons.chat_bubble_outline_rounded;

                    return ListTile(
                      leading: Icon(icon, color: const Color(0xFF1B6E3D)),
                      title: Text(item.disease, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Crop: ${item.crop} • ${item.createdAt.toString().split(' ').first}'),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HotspotPoint {
  final String crop;
  final String disease;
  final String district;
  final String state;
  final DateTime createdAt;
  final int sourcePriority; // 1 = AI, 2 = Expert, 3 = Community

  _HotspotPoint({
    required this.crop,
    required this.disease,
    required this.district,
    required this.state,
    required this.createdAt,
    required this.sourcePriority,
  });
}
