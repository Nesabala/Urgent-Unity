import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

class CrowdZone {
  final String id;
  final LatLng center;
  final double radiusMeters;
  final int threshold;

  CrowdZone({
    required this.id,
    required this.center,
    required this.radiusMeters,
    required this.threshold,
  });
}

class CrowdAlertService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Mock zone data – you can replace this with dynamic zones from Firebase
  List<CrowdZone> getZones() {
    return [
      CrowdZone(
        id: 'panchavati',
        center: LatLng(19.9975, 73.7898),
        radiusMeters: 150,
        threshold: 500,
      ),
      CrowdZone(
        id: 'tapovan',
        center: LatLng(19.9970, 73.7810),
        radiusMeters: 200,
        threshold: 300,
      ),
    ];
  }

  /// Check if the user is in a crowded zone
  Future<String?> checkCrowdAlert(LatLng userLocation) async {
    final zones = getZones();
    final distance = Distance();

    for (final zone in zones) {
      final d = distance(userLocation, zone.center);
      if (d < zone.radiusMeters) {
        final count = await _getCurrentCount(zone.id);
        if (count >= zone.threshold) {
          return "⚠️ Area '${zone.id}' is overcrowded! Please move to a safer path.";
        }
      }
    }

    return null;
  }

  /// Fetch current crowd count from Firestore
  Future<int> _getCurrentCount(String zoneId) async {
    try {
      final doc = await _firestore.collection('crowd_zones').doc(zoneId).get();
      if (doc.exists && doc.data()!.containsKey('count')) {
        return doc['count'];
      } else {
        return 0;
      }
    } catch (e) {
      print("Error getting crowd count: $e");
      return 0;
    }
  }

  /// Optional: update crowd count (increment/decrement)
  Future<void> updateCrowdCount(String zoneId, int delta) async {
    final ref = _firestore.collection('crowd_zones').doc(zoneId);
    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final current = (snap.exists && snap.data()!.containsKey('count'))
          ? snap['count'] as int
          : 0;
      tx.update(ref, {'count': current + delta});
    });
  }
}
