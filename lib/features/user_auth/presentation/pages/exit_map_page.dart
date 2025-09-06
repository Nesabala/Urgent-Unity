import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:async';

class ExitMapPage extends StatefulWidget {
  const ExitMapPage({Key? key}) : super(key: key);

  @override
  State<ExitMapPage> createState() => _ExitMapPageState();
}

class _ExitMapPageState extends State<ExitMapPage> {
  LatLng? _userLocation;
  LatLng? _nearestExit;
  double? _distanceMeters;
  StreamSubscription<Position>? _positionStream;

  final List<LatLng> exitPoints = [
    LatLng(19.9978, 73.7895), // Exit 1
    LatLng(19.9970, 73.7840), // Exit 2
    LatLng(19.9955, 73.7800), // Exit 3
  ];

  @override
  void initState() {
    super.initState();
    _startRealTimeTracking();
  }

  void _startRealTimeTracking() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location permission denied")),
        );
        return;
      }
    }

    LocationSettings locationSettings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // meters
    );

    _positionStream = Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen((Position position) {
      final userLatLng = LatLng(position.latitude, position.longitude);

      setState(() {
        _userLocation = userLatLng;
      });

      _calculateNearestExit(userLatLng);
    });
  }

  void _calculateNearestExit(LatLng userLoc) {
    final Distance distance = Distance();

    double minDistance = double.infinity;
    LatLng? nearest;

    for (LatLng exit in exitPoints) {
      final d = distance(userLoc, exit);
      if (d < minDistance) {
        minDistance = d;
        nearest = exit;
      }
    }

    setState(() {
      _nearestExit = nearest;
      _distanceMeters = minDistance;
    });
  }

  @override
  void dispose() {
    _positionStream?.cancel(); // Important: stop tracking when user leaves page
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nearest Safe Exit")),
      body: _userLocation == null
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              options: MapOptions(
                initialCenter: _userLocation!,
                initialZoom: 17.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c'],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _userLocation!,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.person_pin_circle, color: Colors.blue, size: 40),
                    ),
                    if (_nearestExit != null)
                      Marker(
                        point: _nearestExit!,
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.exit_to_app, color: Colors.red, size: 40),
                      ),
                  ],
                ),
                if (_nearestExit != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [_userLocation!, _nearestExit!],
                        strokeWidth: 4.0,
                        color: Colors.green,
                      ),
                    ],
                  ),
              ],
            ),
      bottomNavigationBar: _nearestExit != null
          ? Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                "Nearest Exit: ${_nearestExit!.latitude.toStringAsFixed(5)}, ${_nearestExit!.longitude.toStringAsFixed(5)}\n"
                "Distance: ${_distanceMeters!.toStringAsFixed(1)} meters",
                textAlign: TextAlign.center,
              ),
            )
          : null,
    );
  }
}


