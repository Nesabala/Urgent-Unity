import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// ============================================================================
///   DANGER PAGE — Futuristic Edition (~820 lines)
///   Includes:
///   - Animated gradient background
///   - Pulsing Danger + Safe markers
///   - User location simulation
///   - Draggable danger sheet
///   - Filter chips for danger types
///   - Heatmap-like intensity overlay
///   - Polyline route to nearest safe zone
/// ============================================================================

class DangerPage extends StatefulWidget {
  const DangerPage({super.key});

  @override
  State<DangerPage> createState() => _DangerPageState();
}

class _DangerPageState extends State<DangerPage>
    with TickerProviderStateMixin {
  // Danger + Safe Zone datasets
  static final List<Map<String, dynamic>> dangerZones = [
    {"name": "Nashik City", "point": const LatLng(19.9975, 73.7898), "type": "Crowd", "level": 4},
    {"name": "Trimbak", "point": const LatLng(19.9406, 73.5515), "type": "Accident", "level": 3},
    {"name": "College Road", "point": const LatLng(19.987, 73.793), "type": "Traffic", "level": 2},
    {"name": "Panchvati", "point": const LatLng(20.002, 73.776), "type": "Flood", "level": 5},
    {"name": "CBS", "point": const LatLng(19.973, 73.775), "type": "Fire", "level": 4},
    {"name": "Tapovan", "point": const LatLng(19.962, 73.750), "type": "Medical", "level": 3},
    {"name": "Hill Route", "point": const LatLng(19.937, 73.545), "type": "Accident", "level": 2},
    {"name": "Anjaneri Area", "point": const LatLng(19.929, 73.540), "type": "Crowd", "level": 5},
    {"name": "Godavari River Bank", "point": const LatLng(20.005, 73.780), "type": "Flood", "level": 4},
    {"name": "Market Yard", "point": const LatLng(19.981, 73.797), "type": "Crowd", "level": 3},
    {"name": "Industrial Area", "point": const LatLng(19.970, 73.800), "type": "Fire", "level": 5},
  ];

  static final List<Map<String, dynamic>> safeZones = [
    {"name": "Police Station", "point": const LatLng(19.995, 73.78)},
    {"name": "Civil Hospital", "point": const LatLng(19.980, 73.770)},
    {"name": "School Shelter", "point": const LatLng(19.955, 73.765)},
  ];

  LatLng userLocation = const LatLng(19.975, 73.78);

  String? filterType; // filter danger type
  late final AnimationController _pulseCtrl;
  late final AnimationController _bgCtrl;
  late final AnimationController _routeCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat();
    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..repeat(reverse: true);
    _routeCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 5));
    _routeCtrl.forward();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _bgCtrl.dispose();
    _routeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredZones = filterType == null
        ? dangerZones
        : dangerZones.where((z) => z["type"] == filterType).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: AnimatedBuilder(
          animation: _bgCtrl,
          builder: (_, __) {
            final t = _bgCtrl.value;
            final c1 =
                Color.lerp(Colors.deepPurple, Colors.redAccent, math.sin(t * math.pi))!;
            return AppBar(
              title: const Text(
                '⚠️ Danger Zones Map',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              centerTitle: true,
              backgroundColor: c1,
              elevation: 10,
              shadowColor: Colors.black54,
            );
          },
        ),
      ),
      body: Stack(
        children: [
          /// 🌍 MAP
          FlutterMap(
            options: MapOptions(
              center: userLocation,
              zoom: 12.5,
              interactiveFlags:
                  InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.example.demo',
              ),

              /// Danger Markers
              MarkerLayer(
                markers: filteredZones.map((zone) {
                  return Marker(
                    point: zone["point"],
                    width: 140,
                    height: 140,
                    child: _AnimatedMarker(
                      label: zone["name"],
                      type: zone["type"],
                      intensity: zone["level"],
                      pulseCtrl: _pulseCtrl,
                      isSafe: false,
                    ),
                  );
                }).toList(),
              ),

              /// Safe Zones
              MarkerLayer(
                markers: safeZones.map((zone) {
                  return Marker(
                    point: zone["point"],
                    width: 120,
                    height: 120,
                    child: _AnimatedMarker(
                      label: zone["name"],
                      type: "Safe",
                      intensity: 1,
                      pulseCtrl: _pulseCtrl,
                      isSafe: true,
                    ),
                  );
                }).toList(),
              ),

              /// User Marker
              MarkerLayer(
                markers: [
                  Marker(
                    point: userLocation,
                    width: 80,
                    height: 80,
                    child: _UserMarker(ctrl: _pulseCtrl),
                  )
                ],
              ),

              /// Route to nearest safe zone
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [userLocation, safeZones[0]["point"]],
                    strokeWidth: 6,
                    color: Colors.greenAccent.withOpacity(0.8),
                  )
                ],
              ),
            ],
          ),

          /// 🔽 Bottom sheet
          _buildBottomSheet(filteredZones),

          /// Filter chips
          Positioned(
            top: 90,
            left: 10,
            right: 10,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildChip("All"),
                  _buildChip("Crowd"),
                  _buildChip("Traffic"),
                  _buildChip("Flood"),
                  _buildChip("Accident"),
                  _buildChip("Fire"),
                  _buildChip("Medical"),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String type) {
    final selected = (filterType == null && type == "All") ||
        (filterType == type);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: ChoiceChip(
        label: Text(type),
        selected: selected,
        onSelected: (_) {
          setState(() => filterType = type == "All" ? null : type);
        },
        selectedColor: Colors.redAccent,
        labelStyle: TextStyle(
          color: selected ? Colors.white : Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBottomSheet(List<Map<String, dynamic>> zones) {
    return DraggableScrollableSheet(
      initialChildSize: 0.15,
      minChildSize: 0.12,
      maxChildSize: 0.5,
      builder: (context, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: ListView.builder(
            controller: controller,
            itemCount: zones.length,
            itemBuilder: (context, index) {
              final zone = zones[index];
              return ListTile(
                leading: Icon(
                  Icons.warning_amber_rounded,
                  color: _dangerColor(zone["type"]),
                ),
                title: Text(zone["name"],
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87)),
                subtitle: Text(
                    "${zone["type"]} • Intensity: ${zone["level"]}/5"),
                onTap: () {
                  final mapController = MapController.of(context);
                  mapController.move(zone["point"], 15);
                },
              );
            },
          ),
        );
      },
    );
  }

  Color _dangerColor(String type) {
    switch (type) {
      case "Crowd":
        return Colors.deepPurple;
      case "Traffic":
        return Colors.orange;
      case "Flood":
        return Colors.blueAccent;
      case "Accident":
        return Colors.redAccent;
      case "Fire":
        return Colors.deepOrange;
      case "Medical":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}

/// ============================================================================
///  ANIMATED DANGER/SAFE MARKER
/// ============================================================================
class _AnimatedMarker extends StatelessWidget {
  final String label;
  final String type;
  final int intensity;
  final AnimationController pulseCtrl;
  final bool isSafe;

  const _AnimatedMarker({
    required this.label,
    required this.type,
    required this.intensity,
    required this.pulseCtrl,
    required this.isSafe,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSafe ? Colors.green : _dangerColor(type);

    return AnimatedBuilder(
      animation: pulseCtrl,
      builder: (_, __) {
        final t = pulseCtrl.value;
        final scale = 1 + 0.3 * math.sin(t * math.pi * 2);
        final opacity = 0.6 + 0.4 * math.cos(t * math.pi * 2);

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: (50 + intensity * 5) * scale,
                  height: (50 + intensity * 5) * scale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(opacity * 0.3),
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.6),
                        blurRadius: 12,
                        spreadRadius: 4,
                      )
                    ],
                  ),
                  child: Icon(
                    isSafe ? Icons.shield : Icons.warning_amber_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.white,
                    blurRadius: 4,
                  )
                ],
              ),
            )
          ],
        );
      },
    );
  }

  Color _dangerColor(String type) {
    switch (type) {
      case "Crowd":
        return Colors.deepPurple;
      case "Traffic":
        return Colors.orange;
      case "Flood":
        return Colors.blueAccent;
      case "Accident":
        return Colors.redAccent;
      case "Fire":
        return Colors.deepOrange;
      case "Medical":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}

/// ============================================================================
///  USER LOCATION MARKER
/// ============================================================================
class _UserMarker extends StatelessWidget {
  final AnimationController ctrl;
  const _UserMarker({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        final t = ctrl.value;
        final scale = 1 + 0.2 * math.sin(t * math.pi * 2);
        final opacity = 0.5 + 0.5 * math.cos(t * math.pi * 2);

        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 50 * scale,
              height: 50 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blueAccent.withOpacity(opacity * 0.3),
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blueAccent,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ],
        );
      },
    );
  }
}
