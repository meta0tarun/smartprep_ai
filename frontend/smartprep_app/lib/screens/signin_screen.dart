// lib/screens/signin_screen.dart
import 'package:flutter/material.dart';
import '../core/shared_prefs_helper.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({Key? key}) : super(key: key);

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();

    // Load existing profile (optional)
    _loadExistingProfile();
  }

  Future<void> _loadExistingProfile() async {
    final name = await SharedPrefsHelper.getProfileName();
    final email = await SharedPrefsHelper.getProfileEmail();
    if (name != null) _nameCtrl.text = name;
    if (email != null) _emailCtrl.text = email;
  }

  @override
  void dispose() {
    _anim.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _continueAsGuest() async {
    setState(() => _loading = true);
    await SharedPrefsHelper.setProfileName('Guest User');
    await SharedPrefsHelper.setProfileEmail('');
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/home');
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();

    await SharedPrefsHelper.setProfileName(name.isEmpty ? 'User' : name);
    await SharedPrefsHelper.setProfileEmail(email);

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/home');
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    await SharedPrefsHelper.setProfileName('Google User');
    await SharedPrefsHelper.setProfileEmail('user@gmail.com');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Google sign-in simulated (replace with real auth later)')),
    );
    Navigator.pushReplacementNamed(context, '/home');
  }

  String? _emailValidator(String? v) {
    if (v == null || v.trim().isEmpty) return null; // optional
    final email = v.trim();
    final emailRegex = RegExp(r"^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$");
    if (!emailRegex.hasMatch(email)) return 'Enter a valid email or leave blank';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryStart = Color(0xFF00C6FF);
    const Color primaryEnd = Color(0xFF0072FF);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // subtle background gradient to match onboarding
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF5B86E5), Color(0xFF36D1DC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              // Make the whole screen scrollable to avoid overflow on small devices
              child: SingleChildScrollView(
                child: FadeTransition(
                  opacity: _fade,
                  child: SlideTransition(
                    position: _slide,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // back / title row
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                              onPressed: () => Navigator.pop(context),
                            ),
                            const SizedBox(width: 6),
                            const Text('Sign in',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18)),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // center card (constrained size to avoid overflow)
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // headline
                                    Row(
                                      children: [
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.12),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.school, color: Colors.white, size: 28),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: const [
                                              Text('Welcome back',
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.w800)),
                                              SizedBox(height: 4),
                                              Text('Sign in or continue as guest',
                                                  style: TextStyle(
                                                      color: Colors.white70, fontSize: 13)),
                                            ],
                                          ),
                                        )
                                      ],
                                    ),

                                    const SizedBox(height: 18),

                                    // form
                                    Form(
                                      key: _formKey,
                                      child: Column(
                                        children: [
                                          TextFormField(
                                            controller: _nameCtrl,
                                            style: const TextStyle(color: Colors.white),
                                            decoration: InputDecoration(
                                              labelText: 'Full name (optional)',
                                              labelStyle: const TextStyle(color: Colors.white70),
                                              filled: true,
                                              fillColor: Colors.white.withOpacity(0.03),
                                              border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(10),
                                                  borderSide: BorderSide.none),
                                              prefixIcon: const Icon(Icons.person, color: Colors.white70),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          TextFormField(
                                            controller: _emailCtrl,
                                            style: const TextStyle(color: Colors.white),
                                            keyboardType: TextInputType.emailAddress,
                                            validator: _emailValidator,
                                            decoration: InputDecoration(
                                              labelText: 'Email (optional)',
                                              labelStyle: const TextStyle(color: Colors.white70),
                                              filled: true,
                                              fillColor: Colors.white.withOpacity(0.03),
                                              border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(10),
                                                  borderSide: BorderSide.none),
                                              prefixIcon: const Icon(Icons.email_outlined, color: Colors.white70),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          // Primary CTA
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton(
                                              onPressed: _loading ? null : _submitForm,
                                              style: ElevatedButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(vertical: 14),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12)),
                                                elevation: 3,
                                                backgroundColor: Colors.transparent,
                                                shadowColor: Colors.black45,
                                              ),
                                              child: Ink(
                                                decoration: BoxDecoration(
                                                  gradient: const LinearGradient(colors: [primaryStart, primaryEnd]),
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                                  child: _loading
                                                      ? const SizedBox(
                                                    height: 18,
                                                    width: 18,
                                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                                  )
                                                      : const Text('Continue',
                                                      style: TextStyle(
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.w700,
                                                          fontSize: 15)),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),

                                          // Google sign-in (stub) - safe network image with fallback
                                          SizedBox(
                                            width: double.infinity,
                                            child: OutlinedButton.icon(
                                              onPressed: _loading ? null : _signInWithGoogle,
                                              icon: SizedBox(
                                                width: 20,
                                                height: 20,
                                                child: Image.network(
                                                  // NOTE: this URL is an SVG which Image.network may not render.
                                                  // Preferred: replace with a local PNG asset 'assets/google_logo.png'
                                                  'https://upload.wikimedia.org/wikipedia/commons/5/53/Google_%22G%22_Logo.svg',
                                                  width: 20,
                                                  height: 20,
                                                  fit: BoxFit.contain,
                                                  // If the network image fails (404 / unsupported), show a safe fallback
                                                  errorBuilder: (context, error, stackTrace) {
                                                    return const Icon(Icons.account_circle, size: 20, color: Colors.white70);
                                                  },
                                                ),
                                              ),
                                              label: const Padding(
                                                padding: EdgeInsets.symmetric(vertical: 12),
                                                child: Text('Sign in with Google (demo)',
                                                    style: TextStyle(fontWeight: FontWeight.w600)),
                                              ),
                                              style: OutlinedButton.styleFrom(
                                                side: BorderSide(color: Colors.white.withOpacity(0.12)),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                foregroundColor: Colors.white,
                                                backgroundColor: Colors.white.withOpacity(0.02),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(height: 12),

                                          // Guest link
                                          TextButton(
                                            onPressed: _loading ? null : _continueAsGuest,
                                            child: Text('Continue as guest',
                                                style: TextStyle(color: Colors.white.withOpacity(0.9))),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    // privacy / small note
                                    Text(
                                      'By continuing you agree to the Terms & Privacy Policy (demo).',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),
                      ],
                    ),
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
