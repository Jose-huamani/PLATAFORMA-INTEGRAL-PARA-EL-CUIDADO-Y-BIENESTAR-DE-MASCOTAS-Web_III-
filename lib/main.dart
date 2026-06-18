import 'package:flutter/material.dart';
import 'config/app_theme.dart';
import 'screens/auth/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PetHomeApp());
}

class PetHomeApp extends StatelessWidget {
  const PetHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PetHome',
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
