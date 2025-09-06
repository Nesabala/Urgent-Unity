import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'Donate2.dart';
import 'home_page.dart';
import 'Notifications.dart';
import 'DangerPage.dart';

class Donate extends StatefulWidget {
  const Donate({super.key});

  @override
  _DonateState createState() => _DonateState();
}

class _DonateState extends State<Donate> {
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  void _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentPosition = position;
      });
    } catch (e) {
      print("Error getting current location: $e");
    }
  }

  double _calculateDistance(double latitude, double longitude) {
    if (_currentPosition == null) {
      return 0.0;
    }
    double distanceInMeters = Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      latitude,
      longitude,
    );
    return distanceInMeters / 1000;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Donate'),
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF646ADA),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: StreamBuilder(
          stream: FirebaseFirestore.instance.collection('requests').snapshots(),
          builder:
              (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            List<DocumentSnapshot> sortedDonations = snapshot.data!.docs;
            sortedDonations.sort((a, b) {
              final dataA = a.data() as Map<String, dynamic>;
              final dataB = b.data() as Map<String, dynamic>;

              double latA = (dataA['latitude'] ?? 0.0).toDouble();
              double lonA = (dataA['longitude'] ?? 0.0).toDouble();
              double latB = (dataB['latitude'] ?? 0.0).toDouble();
              double lonB = (dataB['longitude'] ?? 0.0).toDouble();

              double distanceA = _calculateDistance(latA, lonA);
              double distanceB = _calculateDistance(latB, lonB);

              return distanceA.compareTo(distanceB);
            });

            return ListView(
              children: sortedDonations.map((document) {
                Map<String, dynamic> requestData =
                    document.data() as Map<String, dynamic>;

                if (_currentPosition == null) {
                  return const SizedBox();
                }

                double lat = (requestData['latitude'] ?? 0.0).toDouble();
                double lon = (requestData['longitude'] ?? 0.0).toDouble();
                double distanceInKm = _calculateDistance(lat, lon);

                Timestamp timestamp = requestData['time'] ?? Timestamp.now();
                DateTime requestTime = timestamp.toDate();
                String timeString =
                    '${requestTime.hour}:${requestTime.minute}:${requestTime.second}';

                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    width: double.infinity,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.8),
                          spreadRadius: 3,
                          blurRadius: 7,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Donate2(
                              requestData: requestData,
                              documentId: document.id,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 16),
                        alignment: Alignment.center,
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontFamily: 'Italic',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Request: ${requestData['name'] ?? 'N/A'}',
                                style: const TextStyle(
                                  fontFamily: 'times new roman',
                                  color: Colors.black,
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.location_on),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Distance: ${distanceInKm.toStringAsFixed(2)} km',
                                    style: const TextStyle(
                                      fontFamily: 'times new roman',
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Text(
                            'Address: ${requestData['address'] ?? 'N/A'}',
                            style: const TextStyle(
                              fontFamily: 'times new roman',
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dangerous),
            label: 'Danger',
          ),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Notifications()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DangerPage()),
            );
          }
        },
      ),
    );
  }
}
