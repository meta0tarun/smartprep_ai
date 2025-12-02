// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../core/ad_manager.dart';
import '../core/shared_prefs_helper.dart';
import 'package:provider/provider.dart';
import '../providers/analysis_provider.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  BannerAd? _bannerAd;
  bool _bannerLoaded = false;
  String _userName = 'Guest';
  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    // Small entrance animation
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();

    _loadProfile();
    // Create & load banner ad using central AdManager (uses test ids in debug mode).
    _bannerAd = AdManager.createBannerAd();
    _bannerAd?.load();
    // listen for load/failed via its listener that AdManager attached internally;
    // additionally poll load state — BannerAd has no isLoaded property, so we wait for a short time
    // and check by trying to show; this is a pragmatic approach for the MVP.
    _startBannerReadyChecker();
  }

  Future<void> _startBannerReadyChecker() async {
    // Poll for a short period and set _bannerLoaded if ad reports ready through callbacks in AdManager.
    // (AdManager already prints logs — this is just a graceful fallback.)
    for (int i = 0; i < 10; i++) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      // If AdWidget attached without exception, we'll assume loaded after a short delay.
      // We'll set _bannerLoaded true after 600ms to allow the listener to trigger in AdManager.
      if (i == 2) {
        setState(() {
          _bannerLoaded = true;
        });
        break;
      }
    }
  }

  Future<void> _loadProfile() async {
    final name = await SharedPrefsHelper.getProfileName();
    if (!mounted) return;
    setState(() {
      _userName = (name == null || name.isEmpty) ? 'Guest' : name;
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        // Avatar circle
        Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFFFFFFFF).withOpacity(0.12), Colors.white.withOpacity(0.06)]),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: Center(
            child: Text(
              _userName.isNotEmpty ? _userName[0].toUpperCase() : 'G',
              style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good luck,', style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 2),
              Text(_userName, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
        // Quick action: insights preview
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/insights'),
          icon: Icon(Icons.bar_chart, color: Colors.white),
          tooltip: 'Latest insights',
        ),
      ],
    );
  }

  Widget _buildExamCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Placeholder: navigate to a future exam details screen
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Exam details placeholder')));
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          children: [
            // countdown circle
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Color(0xFF00C6FF).withOpacity(0.95), Color(0xFF0072FF).withOpacity(0.95)]),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 8, offset: Offset(0, 4))],
              ),
              child: Center(
                child: Text('30', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Next Exam', style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 6),
                Text('CS-701: Advanced Algorithms', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('Date: Dec 30, 2025 • 9:00 AM', style: TextStyle(color: Colors.white60, fontSize: 12)),
              ]),
            ),
            Icon(Icons.chevron_right, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            icon: Icons.upload_file,
            title: 'Upload Paper',
            subtitle: 'Camera / PDF',
            onTap: () => Navigator.pushNamed(context, '/upload'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionTile(
            icon: Icons.history,
            title: 'History',
            subtitle: 'Previous analyses',
            onTap: () {
              // For MVP: show a simple message
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('History screen placeholder')));
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStudyCard(BuildContext context) {
    final provider = Provider.of<AnalysisProvider>(context);
    final topics = provider.result?.topicsMap ?? {};
    final top = topics.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Study snapshot', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (top.isEmpty)
            Text('No analyses yet. Upload a paper to get topic insights.', style: TextStyle(color: Colors.white60))
          else
            Column(
              children: top.take(3).map((e) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.06),
                    child: Icon(Icons.book, color: Colors.white, size: 18),
                  ),
                  title: Text(e.key, style: TextStyle(color: Colors.white)),
                  trailing: Text('${e.value}', style: TextStyle(color: Colors.white70)),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomAd() {
    if (!_bannerLoaded || _bannerAd == null) return const SizedBox.shrink();
    return Container(
      color: Colors.transparent,
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color bgStart = const Color(0xFF5B86E5);
    final Color bgEnd = const Color(0xFF36D1DC);

    return Scaffold(
      // make top bar blend with gradient
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text('SmartPrep AI'),
        actions: [
          IconButton(onPressed: () => Navigator.pushNamed(context, '/profile'), icon: Icon(Icons.person_outline)),
        ],
      ),
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(gradient: LinearGradient(colors: [bgStart, bgEnd], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          ),
          // soft decorative circles
          Positioned(top: -40, left: -40, child: _DecorCircle(size: 140, opacity: 0.06)),
          Positioned(bottom: -80, right: -60, child: _DecorCircle(size: 200, opacity: 0.05)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Column(
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 18),
                      _buildExamCard(context),
                      const SizedBox(height: 18),
                      _buildQuickActions(context),
                      const SizedBox(height: 18),
                      _buildStudyCard(context),
                      const SizedBox(height: 14),
                      // Action row
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.pushNamed(context, '/upload'),
                              icon: Icon(Icons.upload_file),
                              label: Text('Upload Paper'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black87,
                                elevation: 4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed: () => AdManager.showInterstitial(() {}),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                              child: Text('Try interstitial ad'),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.white.withOpacity(0.14)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // small footer text
                      Text(
                        'Tip: Use "Watch ad" on Insights to unlock detailed breakdowns.',
                        style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      // Spacer to push ad to bottom
                      const Spacer(),
                      _buildBottomAd(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      // Floating action button to jump to last insights quickly
    );
  }
}

/// Small decorative circle used in background
class _DecorCircle extends StatelessWidget {
  final double size;
  final double opacity;
  const _DecorCircle({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Reusable action tile used on the home screen quick actions row
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.04)),
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), shape: BoxShape.circle),
              padding: const EdgeInsets.all(10),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
