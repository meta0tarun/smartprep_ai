// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/shared_prefs_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  String _name = 'Guest User';
  String _email = '';
  int _uploads = 0;
  int _analyses = 0;
  bool _loading = true;

  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();

    _loadProfileData();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    setState(() => _loading = true);
    final name = await SharedPrefsHelper.getProfileName();
    final email = await SharedPrefsHelper.getProfileEmail();
    final uploads = await SharedPrefsHelper.getUploads();
    final analyses = await SharedPrefsHelper.getAnalyses();

    setState(() {
      _name = (name == null || name.isEmpty) ? 'Guest User' : name;
      _email = (email == null) ? '' : email;
      _uploads = uploads;
      _analyses = analyses;
      _loading = false;
    });
  }

  Future<void> _signOut() async {
    await SharedPrefsHelper.clearProfile();
    // After clearing, navigate to sign-in and remove stack
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/signin', (route) => false);
  }

  Future<void> _editProfile() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) {
        final nameCtrl = TextEditingController(text: _name == 'Guest User' ? '' : _name);
        final emailCtrl = TextEditingController(text: _email);
        final formKey = GlobalKey<FormState>();
        return AlertDialog(
          title: const Text('Edit profile'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full name (optional)'),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email (optional)'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final email = v.trim();
                    final regex = RegExp(r"^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$");
                    return regex.hasMatch(email) ? null : 'Enter a valid email or leave blank';
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? true) {
                  Navigator.pop(ctx, {'name': nameCtrl.text.trim(), 'email': emailCtrl.text.trim()});
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      final newName = result['name'] ?? '';
      final newEmail = result['email'] ?? '';
      await SharedPrefsHelper.setProfileName(newName.isEmpty ? 'Guest User' : newName);
      await SharedPrefsHelper.setProfileEmail(newEmail);
      await _loadProfileData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
    }
  }

  Future<void> _incrementUploadsDemo() async {
    final next = await SharedPrefsHelper.incrementUploads();
    setState(() => _uploads = next);
  }

  Future<void> _incrementAnalysesDemo() async {
    final next = await SharedPrefsHelper.incrementAnalyses();
    setState(() => _analyses = next);
  }

  Future<void> _copyEmail() async {
    if (_email.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _email));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email copied to clipboard')));
  }

  @override
  Widget build(BuildContext context) {
    final bgStart = const Color(0xFF5B86E5);
    final bgEnd = const Color(0xFF36D1DC);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            icon: const Icon(Icons.edit),
            onPressed: _editProfile,
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_outlined),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Sign out?'),
                  content: const Text('This will clear local profile data (demo). Continue?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out')),
                  ],
                ),
              );
              if (confirmed == true) await _signOut();
            },
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [bgStart, bgEnd], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: RefreshIndicator(
                onRefresh: _loadProfileData,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: Column(
                          children: [
                            const SizedBox(height: 8),
                            // Profile header card
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.04),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                                ),
                                child: Row(
                                  children: [
                                    // Avatar
                                    Container(
                                      width: 90,
                                      height: 90,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(colors: [Colors.white.withOpacity(0.12), Colors.white.withOpacity(0.06)]),
                                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 8, offset: const Offset(0, 4))],
                                      ),
                                      child: Center(
                                        child: Text(
                                          _name.isNotEmpty ? _name[0].toUpperCase() : 'G',
                                          style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        _loading
                                            ? const SizedBox(height: 20, width: 120, child: LinearProgressIndicator())
                                            : Text(_name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                                        const SizedBox(height: 6),
                                        Row(children: [
                                          Expanded(
                                            child: _email.isEmpty
                                                ? Text('No email provided', style: TextStyle(color: Colors.white70))
                                                : Row(
                                                    children: [
                                                      Expanded(child: Text(_email, style: TextStyle(color: Colors.white70))),
                                                      IconButton(onPressed: _copyEmail, icon: const Icon(Icons.copy, size: 18, color: Colors.white54)),
                                                    ],
                                                  ),
                                          ),
                                        ]),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            ElevatedButton.icon(
                                              onPressed: _editProfile,
                                              icon: const Icon(Icons.edit, size: 18),
                                              label: const Text('Edit'),
                                              style: ElevatedButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            OutlinedButton(
                                              onPressed: _signOut,
                                              child: const Text('Sign out'),
                                              style: OutlinedButton.styleFrom(
                                                side: BorderSide(color: Colors.white.withOpacity(0.08)),
                                                foregroundColor: Colors.white,
                                              ),
                                            ),
                                          ],
                                        )
                                      ]),
                                    )
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // Stats row
                            Row(
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    label: 'Papers',
                                    value: '$_uploads',
                                    icon: Icons.upload_file,
                                    accent: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _StatCard(
                                    label: 'Analyses',
                                    value: '$_analyses',
                                    icon: Icons.analytics_outlined,
                                    accent: Colors.white,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            // Action tiles: simulate counters, settings
                            Card(
                              color: Colors.white.withOpacity(0.03),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: Column(
                                children: [
                                  ListTile(
                                    leading: const Icon(Icons.add_box_outlined, color: Colors.white70),
                                    title: const Text('Simulate upload (demo)', style: TextStyle(color: Colors.white)),
                                    trailing: ElevatedButton(
                                      onPressed: _incrementUploadsDemo,
                                      child: const Text('Run'),
                                    ),
                                  ),
                                  const Divider(height: 1, color: Colors.white10),
                                  ListTile(
                                    leading: const Icon(Icons.auto_graph_outlined, color: Colors.white70),
                                    title: const Text('Simulate analysis (demo)', style: TextStyle(color: Colors.white)),
                                    trailing: ElevatedButton(
                                      onPressed: _incrementAnalysesDemo,
                                      child: const Text('Run'),
                                    ),
                                  ),
                                  const Divider(height: 1, color: Colors.white10),
                                  ListTile(
                                    leading: const Icon(Icons.settings_outlined, color: Colors.white70),
                                    title: const Text('Settings', style: TextStyle(color: Colors.white)),
                                    trailing: OutlinedButton(
                                      onPressed: () => Navigator.pushNamed(context, '/settings'),
                                      child: const Text('Open'),
                                    ),
                                  )
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // App info / footer
                            Text('SmartPrep v0.1 • MVP', style: TextStyle(color: Colors.white.withOpacity(0.75))),
                            const SizedBox(height: 8),
                            Text(
                              'Designed for quick revision and topic-level insights',
                              style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 12),
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small stat card used on profile screen
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  const _StatCard({required this.label, required this.value, required this.icon, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
          ])
        ],
      ),
    );
  }
}
