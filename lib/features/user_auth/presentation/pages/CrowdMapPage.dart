import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class CrowdMapPage extends StatefulWidget {
  const CrowdMapPage({super.key});

  @override
  State<CrowdMapPage> createState() => _CrowdMapPageState();
}

class _CrowdMapPageState extends State<CrowdMapPage> {
  final mapController = MapController();
  static const LatLng kumbhCenter = LatLng(19.9975, 73.7898); // Nashik
  LatLng? myLocation;

  @override
  void initState() {
    super.initState();
    updateMyLocationPeriodically();
  }

  void updateMyLocationPeriodically() async {
    while (mounted) {
      try {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        setState(() {
          myLocation = LatLng(position.latitude, position.longitude);
        });

        await FirebaseFirestore.instance
            .collection('locations')
            .doc('user123') // Replace with real user ID
            .set({
          'lat': position.latitude,
          'lng': position.longitude,
          'timestamp': FieldValue.serverTimestamp(),
        });

        await Future.delayed(const Duration(seconds: 30));
      } catch (e) {
        print("Location error: $e");
        await Future.delayed(const Duration(seconds: 30));
      }
    }
  }

  Color getDensityColor(int count) {
    if (count < 10) return Colors.green.withOpacity(0.4);
    if (count < 50) return Colors.orange.withOpacity(0.5);
    return Colors.red.withOpacity(0.5);
  }

  String getEmojiForDensity(int count) {
    if (count < 10) return "🟢";
    if (count < 50) return "🟠";
    return "🔴";
  }

  Future<List<Marker>> loadAmenityMarkers() async {
    final snapshot = await FirebaseFirestore.instance.collection('amenities').get();
    final markers = <Marker>[];

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final lat = data['lat'];
      final lng = data['lng'];
      final type = data['type'] ?? '';

      if (lat == null || lng == null) continue;

      Icon icon;

      switch (type) {
        case 'toilet':
          icon = const Icon(Icons.wc, color: Colors.indigo, size: 26);
          break;
        case 'help':
          icon = const Icon(Icons.volunteer_activism, color: Colors.green, size: 26);
          break;
        case 'tent':
          icon = const Icon(Icons.local_hospital, color: Colors.red, size: 26);
          break;
        default:
          icon = const Icon(Icons.location_on, color: Colors.black, size: 26);
      }

      markers.add(
        Marker(
          point: LatLng(lat, lng),
          child: icon,
        ),
      );
    }

    return markers;
  }

  Future<Widget> buildCrowdCircles(AsyncSnapshot<QuerySnapshot> snapshot) async {
    final circles = <CircleMarker>[];
    final emojiMarkers = <Marker>[];
    final crowdMap = <String, List<LatLng>>{};

    for (var doc in snapshot.data!.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final lat = data['lat'];
      final lng = data['lng'];
      final timestamp = data['timestamp'] as Timestamp?;

      if (lat == null || lng == null || timestamp == null) continue;

      final now = DateTime.now();
      if (now.difference(timestamp.toDate()) > const Duration(minutes: 10)) continue;

      final roundedLat = (lat * 100).round() / 100;
      final roundedLng = (lng * 100).round() / 100;
      final key = "$roundedLat,$roundedLng";

      crowdMap.putIfAbsent(key, () => []);
      crowdMap[key]!.add(LatLng(lat, lng));
    }

    crowdMap.forEach((key, people) {
      final center = people.first;
      final densityColor = getDensityColor(people.length);
      final emoji = getEmojiForDensity(people.length);

      circles.add(CircleMarker(
        point: center,
        color: densityColor,
        radius: 60,
        useRadiusInMeter: true,
        borderStrokeWidth: 1,
        borderColor: Colors.white,
      ));

      emojiMarkers.add(
        Marker(
          point: center,
          child: Text(
            emoji,
            style: const TextStyle(fontSize: 24),
          ),
        ),
      );
    });

    // Add user's location
    if (myLocation != null) {
      emojiMarkers.add(
        Marker(
          point: myLocation!,
          child: const Icon(Icons.my_location, color: Colors.blue, size: 30),
        ),
      );
    }

    // Add amenity markers
    final amenityMarkers = await loadAmenityMarkers();
    emojiMarkers.addAll(amenityMarkers);

    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        center: kumbhCenter,
        zoom: 14,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
          subdomains: const ['a', 'b', 'c'],
        ),
        CircleLayer(circles: circles),
        MarkerLayer(markers: emojiMarkers),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Crowd Map - Kumbh Mela"),
        backgroundColor: Colors.deepOrange,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('locations').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return FutureBuilder<Widget>(
            future: buildCrowdCircles(snapshot),
            builder: (context, crowdSnapshot) {
              if (!crowdSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return crowdSnapshot.data!;
            },
          );
        },
      ),
    );
  }
}
