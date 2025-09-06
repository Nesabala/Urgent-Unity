import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'About',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF4643D6),
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                'assets/wc-removebg-preview.png',
                height: 150,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Welcome to our innovative disaster management app designed to empower communities in times of crisis. Our app serves as a comprehensive platform where users can access critical resources, receive real-time updates, and contribute to collective response efforts.',
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 30),
            Text(
              'What Can You Do?',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            _buildCardItem(
              'Request Assistance',
              'Submit requests for food, water, or medical aid through the app.',
            ),
            _buildCardItem(
              'Donate',
              'Contribute to help those in need during emergencies.',
            ),
            _buildCardItem(
              'Find Missing Persons',
              'Help locate missing people and reunite families.',
            ),
            _buildCardItem(
              'Lookup Safety Camps',
              'Find shelters nearby with location and contact details.',
            ),
            _buildCardItem(
              'Get Live Weather Updates',
              'Receive accurate weather forecasts and alerts.',
            ),
            _buildCardItem(
              'Receive Alert Notifications',
              'Instant updates about disasters and emergency alerts.',
            ),
            const SizedBox(height: 30),
            Text(
              'Join Us in Making a Difference',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'With our app, you can make a meaningful impact. Let’s build a resilient and supportive community—prepared for anything.',
              style: GoogleFonts.poppins(fontSize: 16),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildCardItem(String title, String description) {
    return Card(
      color: const Color(0xFFF7F8FD),
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.indigo[900],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
