import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const HHTApp());
}

class HHTApp extends StatelessWidget {
  const HHTApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ACMM Store',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const LoginScreen(),
    );
  }
}
