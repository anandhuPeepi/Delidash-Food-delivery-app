import 'package:delidash/Pages/auth/login.dart';
import 'package:delidash/Screens/app_entry.dart';
import 'package:delidash/Screens/app_main_screen.dart';
import 'package:delidash/Screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: "https://jaokitongliqlobjrmju.supabase.co",
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imphb2tpdG9uZ2xpcWxvYmpybWp1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjUyMDY2NjIsImV4cCI6MjA4MDc4MjY2Mn0.lcJQE3ZTYg4VXJJ8R4w8syos63Um9cbSTYfaTXWxxB8",
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: AppEntry(
          splash: const SplashScreen(),
          home: AuthCheck(), // ✅
        ),
      ),
    );
  }
}

class AuthCheck extends StatelessWidget {
  final supabase = Supabase.instance.client;

  AuthCheck({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = supabase.auth.currentSession;

        if (session != null) {
          return AppMainScreen();
        } else {
          return LoginPage();
        }
      },
    );
  }
}
