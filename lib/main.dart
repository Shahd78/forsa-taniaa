import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/theme/theme_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/styles/app_theme.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/onboarding/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const SecondChanceApp());
}

class SecondChanceApp extends StatelessWidget {
  const SecondChanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => ThemeCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'Second Chance',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            locale: const Locale('en'),
            builder: (context, child) {
              return Directionality(textDirection: TextDirection.ltr, child: child!);
            },
            home: const OnboardingScreen(),
          );
        },
      ),
    );
  }
}