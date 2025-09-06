import 'package:flutter/material.dart';
import 'home_page.dart';
import 'Notifications.dart';
import 'DangerPage.dart';

class Analysis extends StatelessWidget {
  const Analysis({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kumbh Mela: Past Disaster Analysis'),
        backgroundColor: const Color(0xFF646ADA),
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/background.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.2),
                    Colors.white.withOpacity(0.7),
                  ],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDisaster(
                  year: '2003',
                  title: 'Stampede in Nashik Kumbh Mela',
                  image: 'assets/stampede_2003.jpg',
                  content: [
                    'During the Shahi Snan (royal bath) on August 27, 2003, a stampede occurred in Nashik.',
                    'This led to the death of 39 people and injuries to over 100 pilgrims.',
                    'The overcrowding at the Ramkund bathing ghat caused panic, leading to the fatal rush.',
                    'Lack of crowd control measures and narrow access routes contributed to the tragedy.',
                  ],
                ),
                _buildDisaster(
                  year: '2015',
                  title: 'Stampede and Safety Concerns – Nashik Kumbh',
                  image: 'assets/stampede_2015.jpg',
                  content: [
                    'Ahead of the main Shahi Snan in Trimbakeshwar, panic spread after a false alarm triggered a small stampede.',
                    'Though there were no deaths, several pilgrims were injured due to the rush and crowd density.',
                    'Authorities took immediate steps to improve barricading and create one-way crowd movement.',
                    'The incident raised serious concerns on the preparedness and real-time coordination.',
                  ],
                ),
                _buildDisaster(
                  year: '1978',
                  title: 'Cholera Outbreak – Kumbh Mela, Nashik',
                  image: 'assets/cholera_1978.jpg',
                  content: [
                    'During the 1978 Kumbh Mela, poor sanitation conditions led to a deadly cholera outbreak.',
                    'Hundreds of pilgrims fell ill due to contaminated drinking water and open defecation.',
                    'Health departments were overwhelmed with sudden spike in infections.',
                    'This incident highlighted the need for strong public health planning during mega gatherings.',
                  ],
                ),
                _buildDisaster(
                  year: '1992',
                  title: 'Flood-Triggered Chaos – Trimbak Area',
                  image: 'assets/flood_1992.jpg',
                  content: [
                    'Unexpected heavy rainfall in Trimbak during the 1992 Kumbh led to waterlogging and blocked paths.',
                    'Pilgrims were stranded in tents and some temporary shelters collapsed due to flooding.',
                    'Authorities had to deploy NDRF-like teams for evacuation in parts of the city.',
                    'This disaster underlined the vulnerability of temporary infrastructure to monsoon conditions.',
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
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

  Widget _buildDisaster({
    required String year,
    required String title,
    required String image,
    required List<String> content,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            year,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: Image.asset(
              image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.grey,
                child: const Center(child: Text('Image not found')),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: content
                .map(
                  (line) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.circle, size: 8),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            line,
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 25),
        ],
      ),
    );
  }
}
