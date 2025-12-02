// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/ad_manager.dart';
import 'providers/analysis_provider.dart';
import 'screens/onboarding_screen.dart';
import 'screens/signin_screen.dart';
import 'screens/home_screen.dart';
import 'screens/upload_screen.dart';
import 'screens/processing_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AdManager.initialize();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AnalysisProvider()),
      ],
      child: MaterialApp(
        title: 'SmartPrep',
        theme: ThemeData(primarySwatch: Colors.indigo),
        initialRoute: '/',
        routes: {
          '/': (_) => OnboardingScreen(),
          '/signin': (_) => SignInScreen(),
          '/home': (_) => HomeScreen(),
          '/upload': (_) => UploadScreen(),
          '/processing': (_) => ProcessingScreen(),
          '/insights': (_) => InsightsScreen(),
          '/profile': (_) => ProfileScreen(),
          '/settings': (_) => SettingsScreen(),
        },
      ),
    );
  }
}
