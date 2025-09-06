import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:demo/features/user_auth/firebase_auth_implementatin/firebase_auth_services.dart';
import 'package:demo/features/user_auth/presentation/pages/sign_up_page.dart';
import 'package:demo/global/common/toast.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// ---------------------------------------------------------------------------
///  RESQNET — Signature Login Screen (Showpiece Edition)
///  - Keeps your auth logic intact
///  - Heavy UI polish + animations
///  - Medium-sized, focus-animated input boxes
///  - No file/image name changes
/// ---------------------------------------------------------------------------

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  // ---- Logic (unchanged) ----------------------------------------------------
  bool _isSigning = false;
  final FirebaseAuthService _auth = FirebaseAuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // ---- Animations -----------------------------------------------------------
  late final AnimationController _bgGradCtrl;     // background gradient loop
  late final AnimationController _orbCtrl;        // orbs float/rotate
  late final AnimationController _particleCtrl;   // particle field
  late final AnimationController _staggerCtrl;    // stagger page items
  late final AnimationController _typeCtrl;       // subtitle typewriter
  late final AnimationController _buttonCtrl;     // login button morph

  // focus animations for fields
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passFocus = FocusNode();
  late final AnimationController _emailFocusCtrl;
  late final AnimationController _passFocusCtrl;

  @override
  void initState() {
    super.initState();

    _bgGradCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 16))
      ..repeat(reverse: true);
    _orbCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 10))
      ..repeat();
    _particleCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 12))
      ..repeat();

    _staggerCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
      ..forward();
    _typeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..forward();

    _buttonCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));

    _emailFocusCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    _passFocusCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));

    _emailFocus.addListener(() {
      _emailFocus.hasFocus ? _emailFocusCtrl.forward() : _emailFocusCtrl.reverse();
    });
    _passFocus.addListener(() {
      _passFocus.hasFocus ? _passFocusCtrl.forward() : _passFocusCtrl.reverse();
    });
  }

  @override
  void dispose() {
    _bgGradCtrl.dispose();
    _orbCtrl.dispose();
    _particleCtrl.dispose();
    _staggerCtrl.dispose();
    _typeCtrl.dispose();
    _buttonCtrl.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    _emailFocusCtrl.dispose();
    _passFocusCtrl.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ---- Build ---------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // 1) Animated gradient sky
          AnimatedBuilder(
            animation: _bgGradCtrl,
            builder: (_, __) {
              final t = _bgGradCtrl.value;
              final c1 = Color.lerp(const Color(0xFF0f2027), const Color(0xFF1b3358), t)!;
              final c2 = Color.lerp(const Color(0xFF203a43), const Color(0xFF0e5cad), t)!;
              final c3 = Color.lerp(const Color(0xFF2c5364), const Color(0xFF29a1dd), t)!;
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [c1, c2, c3],
                  ),
                ),
              );
            },
          ),

          // 2) Subtle particle field (canvas)
          AnimatedBuilder(
            animation: _particleCtrl,
            builder: (_, __) => CustomPaint(
              painter: _ParticleFieldPainter(progress: _particleCtrl.value),
              size: Size.infinite,
            ),
          ),

          // 3) Parallax “light-1.png” orbs (use your existing asset)
          _FloatingOrbs(orbCtrl: _orbCtrl),

          // 4) Center glass card + content
          Align(
            alignment: Alignment.center,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 40),
              child: FadeInUp(
                duration: const Duration(milliseconds: 900),
                child: _GlassCard(
                  width: math.min(520, size.width * 0.95),
                  child: _buildFormContent(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- Content -------------------------------------------------------------
  Widget _buildFormContent() {
    return AnimatedBuilder(
      animation: _staggerCtrl,
      builder: (_, __) {
        // Interval helpers
        T(double a, double b) => CurvedAnimation(
              parent: _staggerCtrl,
              curve: Interval(a, b, curve: Curves.easeOut),
            );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logo / Shield avatar
            ScaleTransition(
              scale: Tween<double>(begin: 0.85, end: 1).animate(T(0.00, 0.20)),
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white.withOpacity(0.15),
                child: const Icon(Icons.shield, color: Colors.white, size: 40),
              ),
            ),
            const SizedBox(height: 14),

            // Title
            FadeTransition(
              opacity: T(0.10, 0.30),
              child: const Text(
                "Welcome Back",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),

            // Typewriter subtitle
            const SizedBox(height: 6),
            _Typewriter(
              controller: _typeCtrl,
              text: "Sign in to Urgent Unity to stay safe, connected, and ready.",
              style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 14),
            ),

            const SizedBox(height: 26),

            // Email Field (medium size + focus glow)
            _FocusGlow(
              controller: _emailFocusCtrl,
              child: _MediumInput(
                focusNode: _emailFocus,
                controller: _emailController,
                hintText: "Email",
                icon: Icons.email_rounded,
                keyboardType: TextInputType.emailAddress,
              ),
            ),
            const SizedBox(height: 16),

            // Password Field
            _FocusGlow(
              controller: _passFocusCtrl,
              child: _MediumInput(
                focusNode: _passFocus,
                controller: _passwordController,
                hintText: "Password",
                icon: Icons.lock_rounded,
                obscureText: true,
              ),
            ),

            // Forgot
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FadeInRight(
                duration: const Duration(milliseconds: 700),
                child: TextButton(
                  onPressed: () {}, // TODO: forgot flow here if needed
                  child: Text(
                    "Forgot Password?",
                    style: TextStyle(color: Colors.white.withOpacity(0.85)),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Login button (morphing)
            _MorphingButton(
              controller: _buttonCtrl,
              isLoading: _isSigning,
              onPressed: _onLoginPressed,
              label: "Login",
              icon: Icons.login_rounded,
            ),

            const SizedBox(height: 14),

            // Or divider
            _OrDivider(),

            const SizedBox(height: 14),

            // Google button with micro interactions
            _GoogleButton(onTap: _signInWithGoogle),

            const SizedBox(height: 18),

            // Sign up link
            FadeInUp(
              duration: const Duration(milliseconds: 600),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don’t have an account? ",
                      style: TextStyle(color: Colors.white.withOpacity(0.85))),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const SignUpPage()),
                        (route) => false,
                      );
                    },
                    child: const Text(
                      "Sign Up",
                      style: TextStyle(
                        color: Colors.lightBlueAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ---- Button logic wrapper (keeps your auth intact) -----------------------
  Future<void> _onLoginPressed() async {
    if (_isSigning) return;

    // play press animation
    await _buttonCtrl.forward();
    setState(() => _isSigning = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    final User? user = await _auth.signInWithEmailAndPassword(email, password);

    setState(() => _isSigning = false);
    await _buttonCtrl.reverse();

    if (user != null) {
      showToast(message: "User is successfully signed in");

      final DocumentSnapshot userData =
          await FirebaseFirestore.instance.collection('users').doc(email).get();

      if (!mounted) return;
      Navigator.pushNamed(context, "/home", arguments: {
        'username': userData['name'],
        'contact': userData['mobile'],
      });
    } else {
      showToast(message: "Some error occurred");
    }
  }

  // ---- Google Sign-In (unchanged behavior) ---------------------------------
  Future<void> _signInWithGoogle() async {
    final GoogleSignIn googleSignIn = GoogleSignIn();
    try {
      final GoogleSignInAccount? googleSignInAccount =
          await googleSignIn.signIn();

      if (googleSignInAccount != null) {
        final GoogleSignInAuthentication googleAuth =
            await googleSignInAccount.authentication;

        final AuthCredential credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
          accessToken: googleAuth.accessToken,
        );

        await FirebaseAuth.instance.signInWithCredential(credential);
        if (!mounted) return;
        Navigator.pushNamed(context, "/home");
      }
    } catch (e) {
      showToast(message: "Some error occurred $e");
    }
  }
}

// ===========================================================================
//  Widgets — Building blocks
// ===========================================================================

/// Frosted glass container with subtle border and inner glow
class _GlassCard extends StatelessWidget {
  final double width;
  final Widget child;
  const _GlassCard({required this.width, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 420),
      width: width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            // Frosted blur
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(color: Colors.white.withOpacity(0.08)),
            ),
            // Border + inner highlights
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withOpacity(0.18), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 18,
                    spreadRadius: 2,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.04),
                    blurRadius: 2,
                    spreadRadius: -2,
                    offset: const Offset(0, -1),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// Medium-sized rounded input with icon, reacts to focus & typing
class _MediumInput extends StatefulWidget {
  final FocusNode? focusNode;
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;

  const _MediumInput({
    this.focusNode,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
  });

  @override
  State<_MediumInput> createState() => _MediumInputState();
}

class _MediumInputState extends State<_MediumInput> {
  bool _obscure = false;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 250),
      tween: Tween(begin: 0, end: (widget.focusNode?.hasFocus ?? false) ? 1 : 0),
      builder: (context, t, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          height: 56, // medium height
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12 + 0.05 * t),
            borderRadius: BorderRadius.circular(14 + 2 * t),
            boxShadow: [
              if (t > 0.5)
                BoxShadow(
                  color: Colors.lightBlueAccent.withOpacity(0.25 * t),
                  blurRadius: 22 * t,
                  offset: const Offset(0, 6),
                ),
            ],
            border: Border.all(
              color: Color.lerp(
                    Colors.white.withOpacity(0.18),
                    Colors.lightBlueAccent.withOpacity(0.65),
                    t,
                  ) ??
                  Colors.white24,
              width: 1.2,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              AnimatedScale(
                duration: const Duration(milliseconds: 220),
                scale: 0.95 + 0.05 * t,
                child: Icon(widget.icon, color: Colors.white.withOpacity(0.9)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  focusNode: widget.focusNode,
                  controller: widget.controller,
                  obscureText: _obscure,
                  keyboardType: widget.keyboardType,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: widget.hintText,
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.65)),
                  ),
                ),
              ),
              if (widget.obscureText)
                GestureDetector(
                  onTap: () => setState(() => _obscure = !_obscure),
                  child: AnimatedRotation(
                    duration: const Duration(milliseconds: 220),
                    turns: _obscure ? 0 : 0.5,
                    child: Icon(
                      _obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Glow wrapper used for focus states
class _FocusGlow extends StatelessWidget {
  final AnimationController controller;
  final Widget child;
  const _FocusGlow({required this.controller, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final t = Curves.easeOut.transform(controller.value);
        return Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.lightBlueAccent.withOpacity(0.35 * t),
                blurRadius: 24 * t,
                spreadRadius: 1.2 * t,
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}

/// Fancy morphing primary button with loading state
class _MorphingButton extends StatefulWidget {
  final AnimationController controller;
  final bool isLoading;
  final VoidCallback onPressed;
  final String label;
  final IconData icon;

  const _MorphingButton({
    required this.controller,
    required this.isLoading,
    required this.onPressed,
    required this.label,
    required this.icon,
  });

  @override
  State<_MorphingButton> createState() => _MorphingButtonState();
}

class _MorphingButtonState extends State<_MorphingButton> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.isLoading ? null : widget.onPressed,
        child: AnimatedBuilder(
          animation: widget.controller,
          builder: (_, __) {
            final pressT = widget.controller.value; // 0->1 press down
            final scale = 1 - 0.02 * pressT + (_hovering ? 0.02 : 0);
            return Transform.scale(
              scale: scale,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: widget.isLoading
                        ? [const Color(0xFF56CCF2), const Color(0xFF2F80ED)]
                        : [const Color(0xFF00B4DB), const Color(0xFF0083B0)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: widget.isLoading
                        ? const SizedBox(
                            height: 24, width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4, color: Colors.white))
                        : Row(
                            key: const ValueKey('label'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(widget.icon, color: Colors.white),
                              const SizedBox(width: 10),
                              Text(
                                widget.label,
                                style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w800,
                                  color: Colors.white),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// OR divider with subtle line shimmer
class _OrDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final base = Colors.white.withOpacity(0.25);
    return Row(
      children: [
        Expanded(child: _Line(base: base)),
        const SizedBox(width: 10),
        Text("or", style: TextStyle(color: Colors.white.withOpacity(0.8))),
        const SizedBox(width: 10),
        Expanded(child: _Line(base: base)),
      ],
    );
  }
}

class _Line extends StatefulWidget {
  final Color base;
  const _Line({required this.base});
  @override
  State<_Line> createState() => _LineState();
}

class _LineState extends State<_Line> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = _c.value;
        return Container(
          height: 1.4,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                widget.base,
                Colors.white.withOpacity(0.7 * (0.5 - (t - 0.5).abs()) * 2),
                widget.base
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Google sign-in button with micro hover press
class _GoogleButton extends StatefulWidget {
  final VoidCallback onTap;
  const _GoogleButton({required this.onTap});
  @override
  State<_GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<_GoogleButton> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _hover = true),
        onTapUp: (_) => setState(() => _hover = false),
        onTapCancel: () => setState(() => _hover = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 140),
          scale: _hover ? 1.02 : 1,
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.18)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(FontAwesomeIcons.google, color: Colors.white, size: 18),
                SizedBox(width: 10),
                Text("Sign in with Google",
                    style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Typewriter text for the subtitle
class _Typewriter extends StatelessWidget {
  final AnimationController controller;
  final String text;
  final TextStyle style;
  const _Typewriter({required this.controller, required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final len = (text.length * Curves.easeOut.transform(controller.value)).clamp(0, text.length).toInt();
        return Text(text.substring(0, len), textAlign: TextAlign.center, style: style);
      },
    );
  }
}

/// Floating orbs using your existing `assets/light-1.png`
class _FloatingOrbs extends StatelessWidget {
  final AnimationController orbCtrl;
  const _FloatingOrbs({required this.orbCtrl});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: orbCtrl,
        builder: (_, __) {
          final t = orbCtrl.value;
          return Stack(
            children: [
              _orb(top: 40 + 12 * math.sin(t * math.pi * 2), left: -30, size: 170, rotate: t),
              _orb(top: 120 + 16 * math.sin((t + .33) * math.pi * 2), right: -20, size: 140, rotate: -t),
              _orb(bottom: -30, left: -20, size: 120, rotate: t * 1.5),
              _orb(bottom: 80, right: -30, size: 180, rotate: -t * 1.2),
            ],
          );
        },
      ),
    );
  }

  Widget _orb({double? top, double? left, double? right, double? bottom, required double size, required double rotate}) {
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: Transform.rotate(
        angle: rotate * math.pi * 2,
        child: Opacity(
          opacity: 0.9,
          child: Image.asset('assets/light-1.png', height: size, width: size),
        ),
      ),
    );
  }
}

/// Particle field painter (subtle, elegant)
class _ParticleFieldPainter extends CustomPainter {
  final double progress;
  _ParticleFieldPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7); // deterministic sparkle pattern
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 80; i++) {
      final px = size.width * (rnd.nextDouble());
      final py = size.height * (rnd.nextDouble());
      final phase = rnd.nextDouble() * math.pi * 2;
      final r = 0.6 + 0.6 * math.sin(progress * math.pi * 2 + phase);
      final rad = 0.6 + rnd.nextDouble() * 1.6;

      paint.color = Color.lerp(
            const Color(0x66FFFFFF),
            const Color(0x88B3E5FC),
            r,
          )!;
      canvas.drawCircle(Offset(px, py + 10 * math.sin(progress * 6 + phase)), rad, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleFieldPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
