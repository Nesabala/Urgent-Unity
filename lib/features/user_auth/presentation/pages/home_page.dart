// lib/features/user_auth/presentation/pages/home_page.dart
//
// Polished & animated HomePage (complete, fixed braces).
// - Emergency button top-right
// - Home + user info top-left (tap → profile bottom sheet with email/logout/help)
// - Animated gradient background
// - Animated glass cards with pulsing icons
// - Staggered grid entrance animations
// - Bottom nav (Notifications, Home, Danger)
// - Keeps original navigation target classes (RequestFormPage, Donate, etc.)

import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Keep your original imports - do not rename files
import 'exit_map_page.dart';
import 'Guidelines.dart';
import 'Missing_person.dart';
import 'RequestFormPage.dart';
import 'HelplinePage.dart';
import 'Analysis.dart';
import 'LiveWeatherForecast.dart';
import 'Donate.dart';
import 'Notifications.dart';
import 'AboutPage.dart';
import 'DangerPage.dart';
import 'SafetyCamp.dart';
import 'EmergencyTranslatorPage.dart';
import 'VoiceSearchPage.dart';
import 'CrowdMapPage.dart';

/// ======================================================
/// HOME PAGE - Complete
/// ======================================================
class HomePage extends StatefulWidget {
  final String? username;
  final String? contact;

  const HomePage({super.key, this.username, this.contact});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  // User state
  String _username = '';
  String _contact = '';
  String _email = '';

  // Animations
  late final AnimationController _bgController;
  late final AnimationController _tileEntranceController;
  late final AnimationController _emergencyPulseController;
  late final AnimationController _headerFadeController;

  // Feature list
  late final List<_FeatureItem> _features;

  @override
  void initState() {
    super.initState();

    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
    _tileEntranceController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();
    _emergencyPulseController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _headerFadeController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..forward();

    _features = [
      _FeatureItem(icon: Icons.accessibility, label: 'Request', routeId: 'request'),
      _FeatureItem(icon: Icons.volunteer_activism, label: 'Donate', routeId: 'donate'),
      _FeatureItem(icon: Icons.safety_divider, label: 'Safety Camps', routeId: 'safety_camps'),
      _FeatureItem(icon: Icons.phone, label: 'Helpline Numbers', routeId: 'helpline'),
      _FeatureItem(icon: Icons.checklist, label: 'Do and Don\'ts', routeId: 'guidelines'),
      _FeatureItem(icon: Icons.assessment, label: 'Past Disaster Analysis', routeId: 'analysis'),
      _FeatureItem(icon: Icons.cloud, label: 'Live Weather Forecast', routeId: 'weather'),
      _FeatureItem(icon: Icons.person_search, label: 'Missing Persons', routeId: 'missing'),
      _FeatureItem(icon: Icons.translate, label: 'Emergency Translator', routeId: 'translator'),
      _FeatureItem(icon: Icons.mic, label: 'Voice Search', routeId: 'voice_search'),
      _FeatureItem(icon: Icons.people_alt, label: 'Live Crowd Map', routeId: 'crowd_map'),
      _FeatureItem(icon: Icons.exit_to_app, label: 'Exit Map', routeId: 'exit_map'),
    ];

    _initUser();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _tileEntranceController.dispose();
    _emergencyPulseController.dispose();
    _headerFadeController.dispose();
    super.dispose();
  }

  Future<void> _initUser() async {
    // Priority: widget.username -> Firebase user -> fallback Guest
    try {
      if (widget.username != null && widget.username!.isNotEmpty) {
        setState(() {
          _username = widget.username!;
          _contact = widget.contact ?? '';
        });
        return;
      }

      final User? user = FirebaseAuth.instance.currentUser;
      if (user != null && user.email != null) {
        _email = user.email!;
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.email).get();
        if (doc.exists) {
          setState(() {
            _username = (doc.data()?['name'] ?? '').toString();
            _contact = (doc.data()?['mobile'] ?? '').toString();
          });
        } else {
          setState(() {
            _username = user.displayName ?? user.email!.split('@').first;
            _contact = '';
          });
        }
      } else {
        setState(() {
          _username = 'Guest';
          _contact = widget.contact ?? '';
          _email = '';
        });
      }
    } catch (e) {
      debugPrint('Error fetching user data: $e');
      setState(() {
        _username = widget.username ?? 'Guest';
        _contact = widget.contact ?? '';
        _email = '';
      });
    }
  }

  // Central navigation (keeps your page names)
  void _navigateToFeature(String routeId) {
    switch (routeId) {
      case 'request':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const RequestFormPage()));
        break;
      case 'donate':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const Donate()));
        break;
      case 'safety_camps':
        Navigator.push(context, MaterialPageRoute(builder: (_) => SafetyCamp()));
        break;
      case 'helpline':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const HelplinePage()));
        break;
      case 'guidelines':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const GuidelinesPage()));
        break;
      case 'analysis':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const Analysis()));
        break;
      case 'weather':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const LiveWeatherForecast()));
        break;
      case 'missing':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const MissingPersonPage()));
        break;
      case 'translator':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyTranslatorPage()));
        break;
      case 'voice_search':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceSearchPage()));
        break;
      case 'crowd_map':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const CrowdMapPage()));
        break;
      case 'exit_map':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ExitMapPage()));
        break;
      default:
        Fluttertoast.showToast(msg: 'Feature not implemented: $routeId');
    }
  }

  // Emergency dialog
  void _onEmergencyPressed() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('🚨 Emergency'),
          content: const Text('Do you want to alert emergency contacts or call helpline numbers?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.push(context, MaterialPageRoute(builder: (_) => const HelplinePage()));
              },
              child: const Text('Helpline'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Fluttertoast.showToast(msg: 'Emergency alert sent (placeholder)');
              },
              child: const Text('Send Alert'),
            ),
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          ],
        );
      },
    );
  }

  // Show bottom sheet with user details + actions
  void _showUserInfoSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black.withOpacity(0.85),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(radius: 34, backgroundColor: Colors.blueAccent.withOpacity(0.2), child: const Icon(Icons.person, size: 40, color: Colors.white)),
            const SizedBox(height: 12),
            Text(_username.isNotEmpty ? _username : 'Guest', style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(_email.isNotEmpty ? _email : 'No Email', style: const TextStyle(fontSize: 14, color: Colors.white70)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Logout', style: TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
                Fluttertoast.showToast(msg: "Logged out");
                // navigate to a safe page after logout; replace with your login page if needed
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AboutPage()), (_) => false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.help, color: Colors.lightBlueAccent),
              title: const Text('Help & Support', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Fluttertoast.showToast(msg: "Help & Support Coming Soon!");
              },
            ),
            const SizedBox(height: 10),
          ]),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final bool isWide = mq.size.width > 900;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: PreferredSize(preferredSize: const Size.fromHeight(72), child: _buildAnimatedAppBar()),
      body: Stack(
        children: [
          Positioned.fill(child: _AnimatedGradientBackground(controller: _bgController)),
          // keep banner image if you have it; remove if asset missing
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Opacity(
              opacity: 0.94,
              child: SizedBox(
                height: mq.size.height * 0.26,
                width: double.infinity,
                child: Image.asset('assets/flood-gif-bg-unscreen.gif', fit: BoxFit.cover),
              ),
            ),
          ),
          Positioned.fill(
            child: Column(
              children: [
                SizedBox(height: mq.size.height * 0.22),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: isWide ? 36 : 16, vertical: 8),
                    child: LayoutBuilder(builder: (context, constraints) {
                      if (constraints.maxWidth > 1200) {
                        return _buildGrid(crossAxisCount: 4, tileWidth: constraints.maxWidth / 4 - 32);
                      } else if (constraints.maxWidth > 900) {
                        return _buildGrid(crossAxisCount: 3, tileWidth: constraints.maxWidth / 3 - 28);
                      } else if (constraints.maxWidth > 600) {
                        return _buildGrid(crossAxisCount: 3, tileWidth: constraints.maxWidth / 3 - 20);
                      } else {
                        return _buildGrid(crossAxisCount: 2, tileWidth: constraints.maxWidth / 2 - 16);
                      }
                    }),
                  ),
                ),
              ],
            ),
          ),
          Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomNavigation()),
        ],
      ),
    );
  }

  Widget _buildAnimatedAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.black.withOpacity(0.18),
      automaticallyImplyLeading: false,
      flexibleSpace: ClipRRect(child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8), child: Container(color: Colors.black.withOpacity(0.12)))),
      title: AnimatedBuilder(
        animation: _headerFadeController,
        builder: (context, child) {
          final t = Curves.easeOut.transform(_headerFadeController.value);
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 6),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                GestureDetector(onTap: _showUserInfoSheet, child: _HeaderLeft(username: _username, contact: _contact)),
                _GlowingEmergencyButton(controller: _emergencyPulseController, onTap: _onEmergencyPressed),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGrid({required int crossAxisCount, required double tileWidth}) {
    final tiles = List<Widget>.generate(_features.length, (index) {
      final item = _features[index];
      final stagger = (index / _features.length) * 0.6;
      return _AnimatedFeatureCard(
        index: index,
        total: _features.length,
        controller: _tileEntranceController,
        staggerDelay: stagger,
        icon: item.icon,
        label: item.label,
        onTap: () => _navigateToFeature(item.routeId),
      );
    });

    return GridView.count(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: 18,
      crossAxisSpacing: 18,
      childAspectRatio: 0.96,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      children: tiles,
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.36),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 12, offset: const Offset(0, -6))],
      ),
      child: SafeArea(
        top: false,
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _NavIcon(icon: Icons.notifications, label: 'Notifications', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Notifications()))),
          _NavIcon(icon: Icons.home, label: 'Home', onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()))),
          _NavIcon(icon: Icons.dangerous, label: 'Danger', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DangerPage()))),
        ]),
      ),
    );
  }
}

/// ---------------- Helper Widgets ----------------

class _HeaderLeft extends StatelessWidget {
  final String username;
  final String contact;
  const _HeaderLeft({required this.username, required this.contact, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayName = username.isNotEmpty ? username : 'Guest';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Home', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
      const SizedBox(height: 4),
      Text('Welcome, $displayName', style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ]);
  }
}

class _GlowingEmergencyButton extends StatelessWidget {
  final AnimationController controller;
  final VoidCallback onTap;
  const _GlowingEmergencyButton({required this.controller, required this.onTap, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final t = controller.value;
          final scale = 1.0 + 0.06 * (0.5 + 0.5 * math.sin(t * math.pi * 2));
          return Transform.scale(
            scale: scale,
            child: Container(padding: const EdgeInsets.all(10), decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Colors.redAccent, Colors.deepOrangeAccent])), child: const Icon(Icons.warning, color: Colors.white)),
          );
        },
      ),
    );
  }
}

class _FeatureItem {
  final IconData icon;
  final String label;
  final String routeId;
  _FeatureItem({required this.icon, required this.label, required this.routeId});
}

class _AnimatedFeatureCard extends StatefulWidget {
  final int index;
  final int total;
  final AnimationController controller;
  final double staggerDelay;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _AnimatedFeatureCard({required this.index, required this.total, required this.controller, required this.staggerDelay, required this.icon, required this.label, required this.onTap, Key? key})
      : super(key: key);

  @override
  State<_AnimatedFeatureCard> createState() => _AnimatedFeatureCardState();
}

class _AnimatedFeatureCardState extends State<_AnimatedFeatureCard> with SingleTickerProviderStateMixin {
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideIn;
  late final AnimationController _pressController;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    final start = widget.staggerDelay;
    final end = (widget.staggerDelay + 0.6).clamp(0.0, 1.0);
    _fadeIn = CurvedAnimation(parent: widget.controller, curve: Interval(start, end, curve: Curves.easeOut));
    _slideIn = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(CurvedAnimation(parent: widget.controller, curve: Interval(start, end, curve: Curves.easeOut)));
    widget.controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  Future<void> _onPressed() async {
    await _pressController.forward();
    await _pressController.reverse();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final scale = 1.0 - (_pressController.value * 0.08);

    return Opacity(
      opacity: _fadeIn.value,
      child: SlideTransition(
        position: _slideIn,
        child: Transform.scale(
          scale: scale,
          child: GestureDetector(
            onTap: _onPressed,
            onTapDown: (_) => _pressController.forward(),
            onTapUp: (_) => _pressController.reverse(),
            onTapCancel: () => _pressController.reverse(),
            child: MouseRegion(cursor: SystemMouseCursors.click, child: _FeatureCard(icon: widget.icon, label: widget.label)),
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatefulWidget {
  final IconData icon;
  final String label;
  const _FeatureCard({required this.icon, required this.label, Key? key}) : super(key: key);

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> with SingleTickerProviderStateMixin {
  late final AnimationController _iconPulseController;

  @override
  void initState() {
    super.initState();
    _iconPulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _iconPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(colors: [Colors.blue.shade900.withOpacity(0.64), Colors.blueAccent.withOpacity(0.56)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.22), blurRadius: 14, offset: const Offset(0, 8))],
          border: Border.all(color: Colors.white.withOpacity(0.04)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.all(18),
              alignment: Alignment.center,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                AnimatedBuilder(
                  animation: _iconPulseController,
                  builder: (context, child) {
                    final t = _iconPulseController.value;
                    final wobble = 0.03 * math.sin(DateTime.now().millisecondsSinceEpoch / 420.0);
                    final scale = 0.92 + (0.08 * t) + wobble;
                    final alpha = 0.55 + 0.45 * (0.5 + 0.5 * math.cos(t * 2 * math.pi));
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.04 * alpha), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12 * alpha), blurRadius: 6, offset: const Offset(0, 4))]),
                        child: Icon(widget.icon, size: 44, color: Colors.white.withOpacity(0.96)),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                AnimatedOpacity(opacity: 1, duration: const Duration(milliseconds: 600), child: Text(widget.label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Animated morphing gradient background with subtle glow painter
class _AnimatedGradientBackground extends StatelessWidget {
  final AnimationController controller;
  const _AnimatedGradientBackground({required this.controller, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = controller.value;
        final c1 = Color.lerp(const Color(0xFF2A2F72), const Color(0xFF4B2B8D), (0.5 + 0.5 * math.sin(t * 2 * math.pi)))!;
        final c2 = Color.lerp(const Color(0xFF0B84FF), const Color(0xFF00C6FF), (0.5 + 0.5 * math.cos(t * 2 * math.pi)))!;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment(-0.8 + 0.8 * math.cos(t * 2 * math.pi), -1), end: Alignment(0.8 * math.sin(t * 2 * math.pi), 1), colors: [c1, c2]),
          ),
          child: CustomPaint(painter: _BackgroundGlowPainter(progress: t)),
        );
      },
    );
  }
}

class _BackgroundGlowPainter extends CustomPainter {
  final double progress;
  _BackgroundGlowPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final center = Offset(size.width * (0.2 + 0.6 * (0.5 + 0.5 * math.cos(progress * 2 * math.pi))), size.height * 0.2);
    paint.shader = RadialGradient(colors: [Colors.white.withOpacity(0.04), Colors.transparent]).createShader(Rect.fromCircle(center: center, radius: size.width * 0.7));
    canvas.drawCircle(center, size.width * 0.7, paint);

    final center2 = Offset(size.width * (0.8 - 0.6 * (0.5 + 0.5 * math.cos(progress * 2 * math.pi))), size.height * 0.9);
    paint.shader = RadialGradient(colors: [Colors.white.withOpacity(0.03), Colors.transparent]).createShader(Rect.fromCircle(center: center2, radius: size.width * 0.5));
    canvas.drawCircle(center2, size.width * 0.5, paint);
  }

  @override
  bool shouldRepaint(covariant _BackgroundGlowPainter oldDelegate) => oldDelegate.progress != progress;
}

/// Small bottom nav icon
class _NavIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _NavIcon({required this.icon, required this.label, required this.onTap, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: Colors.white, size: 20), const SizedBox(height: 4), Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11))]),
        ),
      ),
    );
  }
}
