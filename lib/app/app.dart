import 'package:flutter/material.dart';

import '../screens/authentication/welcome_screen.dart';
import '../screens/authentication/login.dart';
import '../screens/authentication/register_screen.dart';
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
      home: const WelcomeScreen(),
      routes: {
        LoginScreen.routeName:(context) => LoginScreen(),
        RegisterScreen.routeName:(context) => RegisterScreen(),
        HomeScreen.routeName:(context) => HomeScreen(),
      },
    );
  }
}
