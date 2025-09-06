import 'package:flutter/material.dart';
import 'map_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Donate2 extends StatelessWidget {
  final Map<String, dynamic> requestData;
  final String documentId;

  const Donate2({
    super.key,
    required this.requestData,
    required this.documentId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF646ADA),
        title: const Text('Request Details'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              color: Colors.white.withOpacity(0.95),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 6,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Table(
                      columnWidths: const {
                        0: FlexColumnWidth(1),
                        1: FlexColumnWidth(2),
                      },
                      children: [
                        _buildTableRow('Name:', requestData['name'] ?? 'N/A'),
                        _buildTableRow('Address:', requestData['address'] ?? 'N/A'),
                        _buildTableRow('Mobile:', requestData['mobile_number'] ?? 'N/A'),
                        _buildTableRow('Help Needed:', requestData['help_needed'] ?? 'N/A'),
                        _buildTableRow('Type:', requestData['type'] ?? 'N/A'),
                        _buildTableRow('Quantity:', requestData['quantity_required'] ?? 'N/A'),
                      ],
                    ),
                    const SizedBox(height: 25),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF646ADA),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      icon: const Icon(Icons.volunteer_activism),
                      label: const Text('Donate Now'),
                      onPressed: () => _showDialog(context),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      icon: const Icon(Icons.map),
                      label: const Text('Set Location to Nashik (Kumbh Mela)'),
                      onPressed: () => _updateLocationToMaharashtra(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  TableRow _buildTableRow(String label, dynamic value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            value != null ? value.toString() : 'N/A',
            style: const TextStyle(
              fontSize: 16,
              fontFamily: 'Poppins',
            ),
          ),
        ),
      ],
    );
  }

  void _showDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Thank You!'),
          content: const Text(
            'Your donation is greatly appreciated. Would you like to navigate to the request location?',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Navigate'),
              onPressed: () async {
                try {
                  final latitude = requestData['latitude']?.toDouble();
                  final longitude = requestData['longitude']?.toDouble();

                  if (latitude != null && longitude != null) {
                    await MapUtils.openMap(latitude, longitude);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("⚠️ Location not available")),
                    );
                  }

                  try {
                    await FirebaseFirestore.instance
                        .collection('requests')
                        .doc(documentId)
                        .delete();
                  } catch (e) {
                    print("⚠️ Failed to delete request: $e");
                  }

                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                } catch (e) {
                  print('❌ Error during donation/navigation: $e');
                  Navigator.of(ctx).pop();
                }
              },
            ),
            TextButton(
              child: const Text('Close'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        );
      },
    );
  }

  Future<void> _updateLocationToMaharashtra(BuildContext context) async {
    try {
      await FirebaseFirestore.instance.collection('requests').doc(documentId).update({
        'latitude': 19.9975,
        'longitude': 73.7898,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Location updated to Nashik (Kumbh Mela site)")),
      );
    } catch (e) {
      print("❌ Failed to update location: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Failed to update location")),
      );
    }
  }
}
