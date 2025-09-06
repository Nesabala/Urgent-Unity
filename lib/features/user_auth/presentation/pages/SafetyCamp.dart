import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'home_page.dart';
import 'Notifications.dart';
import 'DangerPage.dart';

class SafetyCamp extends StatelessWidget {
  static final List<Map<String, dynamic>> safetyCamps = [
    {
      'name': 'District Civil Hospital',
      'area': 'Nashik',
      'latitude': 19.9975,
      'longitude': 73.7898,
    },
    {
      'name': 'Trimbakeshwar PHC',
      'area': 'Trimbak',
      'latitude': 19.9365,
      'longitude': 73.5491,
    },
    {
      'name': 'CBS Municipal School',
      'area': 'Nashik Road',
      'latitude': 20.0026,
      'longitude': 73.8135,
    },
    {
      'name': 'Govt. Ashram School',
      'area': 'Peth Taluka',
      'latitude': 20.1110,
      'longitude': 73.6768,
    },
    {
      'name': 'Community Hall Panchavati',
      'area': 'Panchavati',
      'latitude': 20.0084,
      'longitude': 73.7904,
    },
    {
      'name': 'ESIC Hospital',
      'area': 'Satpur',
      'latitude': 19.9426,
      'longitude': 73.7416,
    },
    {
      'name': 'Yashwant Vidyalaya',
      'area': 'Deolali Camp',
      'latitude': 19.9444,
      'longitude': 73.8264,
    },
    {
      'name': 'Indira Gandhi Hospital',
      'area': 'Untwadi',
      'latitude': 19.9802,
      'longitude': 73.7795,
    },
    {
      'name': 'Trimbak Nagar School',
      'area': 'Trimbak',
      'latitude': 19.9381,
      'longitude': 73.5477,
    },
    {
      'name': 'Ganeshwadi Community Center',
      'area': 'Ganeshwadi',
      'latitude': 20.0123,
      'longitude': 73.7846,
    },
  ];

  const SafetyCamp({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Camps'),
        backgroundColor: const Color(0xFF646ADA),
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/background.png', // Replace with your background image path
              fit: BoxFit.cover,
            ),
          ),
          ListView.builder(
            itemCount: safetyCamps.length,
            itemBuilder: (context, index) {
              final camp = safetyCamps[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                child: Card(
                  elevation: 4,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    title: Text(
                      camp['name'],
                      style: const TextStyle(
                        color: Colors.purple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          camp['area'],
                          style: const TextStyle(color: Colors.blue),
                        ),
                      ],
                    ),
                    trailing: ElevatedButton(
                      onPressed: () => _launchMaps(
                          camp['latitude'], camp['longitude']),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text('Navigate'),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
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
        onTap: (int index) {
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

  Future<void> _launchMaps(double latitude, double longitude) async {
    final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }
}

