import 'package:flutter/material.dart';
import 'screens/ai_insight_screen.dart';
import 'screens/dashboard_screen.dart';
import 'theme/app_colors.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VOLT_CORE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryContainer,
          brightness: Brightness.dark,
        ),
      ),
      home: const RootShell(),
    );
  }
}

/// Owns which of the two screens is on-screen so the bottom nav on either
/// screen can actually navigate instead of being decorative.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.02), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      child: _index == 0
          ? DashboardScreen(key: const ValueKey('dashboard'), navIndex: _index, onNavSelect: _select)
          : AiInsightScreen(key: const ValueKey('insight'), navIndex: _index, onNavSelect: _select),
    );
  }
}
