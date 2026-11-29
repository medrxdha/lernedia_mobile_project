import 'package:flutter/material.dart';

import '../screens/home/home_screen.dart';

import '../core/theme/app_theme.dart';

class LernediaApp extends StatelessWidget {
  const LernediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lernedia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
