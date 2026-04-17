import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/partner/screens/partner_screen.dart';

class App extends ConsumerStatefulWidget {
  final bool showOnboarding;
  const App({super.key, required this.showOnboarding});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late bool _showOnboarding;

  @override
  void initState() {
    super.initState();
    _showOnboarding = widget.showOnboarding;
  }

@override
Widget build(BuildContext context) {
  final router = ref.watch(routerProvider);
  final themeMode = ref.watch(themeProvider);

  if (_showOnboarding) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _lightTheme(),
      darkTheme: _darkTheme(),
      themeMode: themeMode,
      home: OnboardingScreen(onDone: () => setState(() => _showOnboarding = false)),
    );
  }

  return MaterialApp.router(
    title: 'StreakBuddy',
    debugShowCheckedModeBanner: false,
    theme: _lightTheme(),
    darkTheme: _darkTheme(),
    themeMode: themeMode,
    routerConfig: router,
  );
}

ThemeData _lightTheme() {
  const primary = Color(0xFF7C3AED);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: primary, brightness: Brightness.light),
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFFF5F3FF),
    cardColor: Colors.white,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: primary.withValues(alpha: 0.15),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      shape: CircleBorder(),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF7C3AED),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
  );
}

ThemeData _darkTheme() {
  const primary = Color(0xFF9D6FFF);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: primary, brightness: Brightness.dark),
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFF0F0A1E),
    cardColor: const Color(0xFF1E1A2E),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF1E1A2E),
      indicatorColor: primary.withValues(alpha: 0.2),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      shape: CircleBorder(),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1E1A2E),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
  );
}
}