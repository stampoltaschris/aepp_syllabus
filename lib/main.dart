import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
// <--- Αυτό το import έλειπε
import 'screens/health_check_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Φόρτωση .env για το Groq API Key
  await dotenv.load(fileName: ".env");

  // Αρχικοποίηση Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const SyllabusTrackerApp());
}

class SyllabusTrackerApp extends StatelessWidget {
  const SyllabusTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ΑΕΠΠ Syllabus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F172A),
          primary: const Color(0xFF0F172A),
          secondary: const Color(0xFF0284C7),
          surface: const Color(0xFFFFFFFF),
        ),
        cardTheme: const CardThemeData(color: Color(0xFFFFFFFF), elevation: 1),
      ),
      home: const HealthCheckScreen(),
      routes: {'/home': (context) => const HomeScreen()},
    );
  }
}
