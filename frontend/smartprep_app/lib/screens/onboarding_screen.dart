// lib/screens/onboarding_screen.dart
import 'package:flutter/material.dart';
import 'dart:ui';

class OnboardingScreen extends StatefulWidget {
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctr;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctr = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _fade = CurvedAnimation(parent: _ctr, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctr, curve: Curves.easeOutCubic));

    // start animation
    _ctr.forward();
  }

  @override
  void dispose() {
    _ctr.dispose();
    super.dispose();
  }

  // Reusable small feature row widget
  Widget _featureRow(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Theme colors for the screen
    final Color start = const Color(0xFF5B86E5);
    final Color end = const Color(0xFF36D1DC);
    final Color accent = Colors.white;
    final double horizontalPadding = 20;

    return Scaffold(
      // extend body behind status bar to allow gradient to reach top
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [start, end],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Floating decorative shapes
          Positioned(
            top: -60,
            left: -60,
            child: _FloatingCircle(size: 180, color: Colors.white.withOpacity(0.06)),
          ),
          Positioned(
            top: 40,
            right: -40,
            child: _FloatingCircle(size: 110, color: Colors.white.withOpacity(0.04)),
          ),
          Positioned(
            bottom: -70,
            right: -70,
            child: _FloatingCircle(size: 220, color: Colors.white.withOpacity(0.05)),
          ),
          Positioned(
            bottom: 100,
            left: -30,
            child: _FloatingCircle(size: 120, color: Colors.white.withOpacity(0.03)),
          ),

          // Main content with safe area
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Column(
                    children: [
                      const SizedBox(height: 28),

                      // Top-right small "MVP" tag
                      Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('v0.1 • MVP',
                              style: TextStyle(color: Colors.white, fontSize: 12)),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Center card
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                                child: Container(
                                  padding: const EdgeInsets.all(22),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.06),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // App mark + title
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          // Logo circle
                                          Container(
                                            width: 76,
                                            height: 76,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.08)],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.18),
                                                  blurRadius: 8,
                                                  offset: Offset(0, 3),
                                                ),
                                              ],
                                            ),
                                            child: Center(
                                              child: Icon(Icons.lightbulb_outline,
                                                  size: 34, color: accent),
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          // Title & subtitle
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text('SmartPrep',
                                                    style: TextStyle(
                                                      color: accent,
                                                      fontSize: 28,
                                                      fontWeight: FontWeight.w800,
                                                      letterSpacing: 0.2,
                                                    )),
                                                const SizedBox(height: 6),
                                                Text(
                                                  'Upload past papers. Get focused topic insights.',
                                                  style: TextStyle(
                                                    color: Colors.white.withOpacity(0.9),
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 18),

                                      // Benefit bullets
                                      Column(
                                        children: [
                                          _featureRow(Icons.upload_file, 'Fast uploads',
                                              'Camera, gallery or PDF — instant processing'),
                                          const SizedBox(height: 12),
                                          _featureRow(Icons.analytics_outlined, 'Topic insights',
                                              'Top topics, frequency and study plan'),
                                          const SizedBox(height: 12),
                                          _featureRow(Icons.timer, 'Quick to value',
                                              'Results within seconds for each upload'),
                                        ],
                                      ),

                                      const SizedBox(height: 20),

                                      // CTA buttons
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(vertical: 14),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12)),
                                                elevation: 4,
                                                backgroundColor: Colors
                                                    .transparent, // gradient below via Ink
                                                shadowColor: Colors.black.withOpacity(0.3),
                                              ),
                                              onPressed: () => Navigator.pushReplacementNamed(context, '/signin'),
                                              child: Ink(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(colors: [
                                                    const Color(0xFF00C6FF),
                                                    const Color(0xFF0072FF),
                                                  ]),
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  child: const Text(
                                                    'Get Started',
                                                    style: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight: FontWeight.w700,
                                                        fontSize: 16),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 12),

                                      // Secondary action
                                      TextButton(
                                        onPressed: () => Navigator.pushReplacementNamed(context, '/signin'),
                                        child: Text(
                                          'Sign in (already have an account)',
                                          style: TextStyle(color: Colors.white.withOpacity(0.85)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),
                      // Bottom small footer
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text(
                          'Designed for quick revision • Minimal & focused',
                          style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple translucent floating circle used for background decoration
class _FloatingCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _FloatingCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration:
      BoxDecoration(shape: BoxShape.circle, color: color, boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.07),
          blurRadius: 18,
          offset: Offset(0, 8),
        )
      ]),
    );
  }
}
