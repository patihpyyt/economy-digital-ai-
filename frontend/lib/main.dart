import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'presentation/auth/login_screen.dart';
import 'presentation/auth/onboarding_screen.dart';
import 'presentation/auth/register_screen.dart';
import 'presentation/pembeli/screens/dashboard_pembeli_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://dzbphbhgbaguajgiuzpi.supabase.co',
    publishableKey: 'sb_publishable_9a99pPU5W0veu1J480UFJg_3lbIEG9u',
  );

  runApp(const EconomyDigitalApp());
}

class EconomyDigitalApp extends StatelessWidget {
  const EconomyDigitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Economy Digital',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF456BE8),
        ),
        scaffoldBackgroundColor: const Color(0xFFF0F3F8),
        fontFamily: 'Akatab',
      ),
      home: const OnboardingScreen(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/dashboard-pembeli': (_) => const DashboardPembeliScreen(),
      },
    );
  }
}