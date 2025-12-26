import 'package:flutter/material.dart';

import 'screens/category_selector_screen.dart';
import 'screens/game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/progress_report_screen.dart';
import 'screens/session_summary_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'utils/constants.dart';

class KiddoSorterApp extends StatelessWidget {
  const KiddoSorterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kiddo Sorter',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: kPrimaryColor,
        scaffoldBackgroundColor: kBackgroundColor,
        textTheme: const TextTheme(
          headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(fontSize: 18),
        ),
      ),
      routes: {
        '/': (_) => const SplashScreen(),
        '/home': (_) => const HomeScreen(),
        '/game': (_) => const GameScreen(),
        '/settings': (_) => const SettingsScreen(),
        '/category-selector': (_) => const CategorySelectorScreen(),
        '/summary': (_) => const SessionSummaryScreen(),
        '/progress': (_) => const ProgressReportScreen(),
      },
    );
  }
}
