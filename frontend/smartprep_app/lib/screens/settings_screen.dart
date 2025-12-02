// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../core/shared_prefs_helper.dart';

/// Settings screen (polished, minimal UI) for SmartPrep MVP.
/// - Toggles persisted via SharedPrefsHelper
/// - Actions: Clear local data, Reset counters, About, Contact support (demo)
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with SingleTickerProviderStateMixin {
  bool _darkMode = false;
  bool _personalizedAds = true;
  bool _notifications = true;
  String _language = 'English';
  bool _loading = true;

  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(duration: const Duration(milliseconds: 450), vsync: this);
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();

    _loadPrefs();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    setState(() => _loading = true);
    final dark = await SharedPrefsHelper.getDarkMode();
    final ads = await SharedPrefsHelper.getPersonalizedAds();
    final notif = await SharedPrefsHelper.getNotificationsEnabled();
    final lang = await SharedPrefsHelper.getLanguage();
    setState(() {
      _darkMode = dark;
      _personalizedAds = ads;
      _notifications = notif;
      _language = lang ?? 'English';
      _loading = false;
    });
  }

  Future<void> _setDarkMode(bool v) async {
    setState(() => _darkMode = v);
    await SharedPrefsHelper.setDarkMode(v);
    // NOTE: App-level theme application should listen to this preference and update MaterialApp theme.
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Theme updated')));
  }

  Future<void> _setPersonalizedAds(bool v) async {
    setState(() => _personalizedAds = v);
    await SharedPrefsHelper.setPersonalizedAds(v);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(v ? 'Personalized ads enabled' : 'Personalized ads disabled')));
  }

  Future<void> _setNotifications(bool v) async {
    setState(() => _notifications = v);
    await SharedPrefsHelper.setNotificationsEnabled(v);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(v ? 'Notifications enabled' : 'Notifications disabled')));
  }

  Future<void> _setLanguage(String lang) async {
    setState(() => _language = lang);
    await SharedPrefsHelper.setLanguage(lang);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Language set to $lang')));
  }

  Future<void> _clearLocalData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear local data'),
        content: const Text('This will remove all local profile data, counters and cached results. Continue?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );
    if (confirm != true) return;
    await SharedPrefsHelper.clearAll();
    await _loadPrefs();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Local data cleared')));
  }

  Future<void> _resetCounters() async {
    await SharedPrefsHelper.resetCounters();
    await _loadPrefs();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Counters reset')));
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'SmartPrep',
      applicationVersion: 'v0.1 • MVP',
      applicationIcon: const Icon(Icons.school),
      children: const [
        Text('SmartPrep helps you extract topic-level insights from past papers quickly.'),
        SizedBox(height: 8),
        Text('This is an MVP for rapid testing.'),
      ],
    );
  }

  void _contactSupport() {
    // Demo: show support contact info; in production use url_launcher to open mail client.
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Contact support'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('Email: support@smartprep.app'),
            SizedBox(height: 8),
            Text('We typically respond within 48 hours.'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgStart = const Color(0xFF5B86E5);
    final bgEnd = const Color(0xFF36D1DC);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(colors: [bgStart, bgEnd], begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                children: [
                  // Appearance section
                  const Text('Appearance', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Card(
                    color: Colors.white.withOpacity(0.03),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Dark mode', style: TextStyle(color: Colors.white)),
                          subtitle: const Text('Toggle app theme (demo)', style: TextStyle(color: Colors.white70)),
                          value: _darkMode,
                          onChanged: _setDarkMode,
                          secondary: const Icon(Icons.dark_mode, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Ads & privacy
                  const Text('Ads & Privacy', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Card(
                    color: Colors.white.withOpacity(0.03),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Personalized ads', style: TextStyle(color: Colors.white)),
                          subtitle: const Text('Allow personalized ad experience', style: TextStyle(color: Colors.white70)),
                          value: _personalizedAds,
                          onChanged: _setPersonalizedAds,
                          secondary: const Icon(Icons.privacy_tip, color: Colors.white70),
                        ),
                        ListTile(
                          leading: const Icon(Icons.privacy_tip_outlined, color: Colors.white70),
                          title: const Text('Privacy policy', style: TextStyle(color: Colors.white)),
                          trailing: const Icon(Icons.chevron_right, color: Colors.white70),
                          onTap: () {
                            // In prod open privacy URL. For MVP show dialog.
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Privacy policy (demo)'),
                                content: const Text('This is a demo privacy policy placeholder.'),
                                actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Notifications
                  const Text('Notifications', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Card(
                    color: Colors.white.withOpacity(0.03),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Enable notifications', style: TextStyle(color: Colors.white)),
                          subtitle: const Text('Receive reminders and updates (demo)', style: TextStyle(color: Colors.white70)),
                          value: _notifications,
                          onChanged: _setNotifications,
                          secondary: const Icon(Icons.notifications_active, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Language
                  const Text('Language', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Card(
                    color: Colors.white.withOpacity(0.03),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: ListTile(
                      leading: const Icon(Icons.language, color: Colors.white70),
                      title: Text(_language, style: const TextStyle(color: Colors.white)),
                      subtitle: const Text('App language (demo)', style: TextStyle(color: Colors.white70)),
                      trailing: const Icon(Icons.edit, color: Colors.white70),
                      onTap: () async {
                        final selected = await showDialog<String>(
                          context: context,
                          builder: (ctx) => SimpleDialog(
                            title: const Text('Select language'),
                            children: [
                              SimpleDialogOption(onPressed: () => Navigator.pop(ctx, 'English'), child: const Text('English')),
                              SimpleDialogOption(onPressed: () => Navigator.pop(ctx, 'हिन्दी'), child: const Text('हिन्दी')),
                              SimpleDialogOption(onPressed: () => Navigator.pop(ctx, 'ಕನ್ನಡ'), child: const Text('ಕನ್ನಡ')),
                            ],
                          ),
                        );
                        if (selected != null) _setLanguage(selected);
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Device & app controls
                  const Text('Device & App', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Card(
                    color: Colors.white.withOpacity(0.03),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.refresh, color: Colors.white70),
                          title: const Text('Reset counters', style: TextStyle(color: Colors.white)),
                          subtitle: const Text('Reset uploads & analyses counts (demo)', style: TextStyle(color: Colors.white70)),
                          trailing: ElevatedButton(onPressed: _resetCounters, child: const Text('Reset')),
                        ),
                        const Divider(height: 1, color: Colors.white10),
                        ListTile(
                          leading: const Icon(Icons.delete_forever, color: Colors.white70),
                          title: const Text('Clear local data', style: TextStyle(color: Colors.white)),
                          subtitle: const Text('Remove profile and cached results (demo)', style: TextStyle(color: Colors.white70)),
                          trailing: ElevatedButton(
                            onPressed: _clearLocalData,
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                            child: const Text('Clear'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // About & support
                  const Text('Support', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Card(
                    color: Colors.white.withOpacity(0.03),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.info_outline, color: Colors.white70),
                          title: const Text('About', style: TextStyle(color: Colors.white)),
                          trailing: const Icon(Icons.chevron_right, color: Colors.white70),
                          onTap: _showAbout,
                        ),
                        const Divider(height: 1, color: Colors.white10),
                        ListTile(
                          leading: const Icon(Icons.mail_outline, color: Colors.white70),
                          title: const Text('Contact support', style: TextStyle(color: Colors.white)),
                          onTap: _contactSupport,
                        ),
                        const Divider(height: 1, color: Colors.white10),
                        ListTile(
                          leading: const Icon(Icons.star_border, color: Colors.white70),
                          title: const Text('Rate this app', style: TextStyle(color: Colors.white)),
                          subtitle: const Text('Opens app store (demo)', style: TextStyle(color: Colors.white70)),
                          onTap: () {
                            // Production: open store link. For MVP just show snackbar.
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Open store (demo)')));
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
