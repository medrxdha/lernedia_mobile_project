import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lernedia_mobile_project/screens/onboarding/topics_screen.dart';

import '../core/logic/locale_cubit.dart';
import '../core/theme/app_theme.dart';
import '../features/profile/logic/profile_cubit.dart';
import '../l10n/app_localizations.dart';
import '../screens/authentication/login.dart';
import '../screens/authentication/register_screen.dart';
import '../screens/authentication/welcome_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/onboarding/learning_profile_screen.dart';

class LernediaApp extends StatelessWidget {
  const LernediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LocaleCubit()),
        BlocProvider(
          create: (_) => ProfileCubit()..loadProfile(),
        ),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            title: 'Lernedia',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomeScreen(),
            routes: {
              LoginScreen.routeName: (context) => LoginScreen(),
              RegisterScreen.routeName: (context) => RegisterScreen(),
              HomeScreen.routeName: (context) => HomeScreen(),
              LearningProfileScreen.routeName: (context) =>
                  LearningProfileScreen(),
              TopicsScreen.routeName: (context) => TopicsScreen(),
            },
          );
        },
      ),
    );
  }
}