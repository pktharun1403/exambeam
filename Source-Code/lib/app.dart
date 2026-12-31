import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'screens/empty_tab_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class ExamBeamApp extends StatefulWidget {
  const ExamBeamApp({super.key});

  @override
  State<ExamBeamApp> createState() => _ExamBeamAppState();
}

class _ExamBeamAppState extends State<ExamBeamApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  bool _showSplash = true;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      const DashboardScreen(),
      const EmptyTabScreen(
        title: 'Your exams',
        description: 'Exams and important deadlines you add will appear here.',
        icon: Icons.school_outlined,
      ),
      const EmptyTabScreen(
        title: 'Your calendar',
        description: 'See your exam dates and upcoming deadlines in one place.',
        icon: Icons.calendar_month_outlined,
      ),
      const EmptyTabScreen(
        title: 'Saved items',
        description: 'Anything you save for quick access will appear here.',
        icon: Icons.bookmark_border_rounded,
      ),
    ];

    return MaterialApp(
      title: 'ExamBeam',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: _showSplash
          ? const ExamBeamSplashScreen()
          : Scaffold(
              body: IndexedStack(index: _selectedIndex, children: destinations),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
                  NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school), label: 'Exams'),
                  NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Calendar'),
                  NavigationDestination(icon: Icon(Icons.bookmark_border_rounded), selectedIcon: Icon(Icons.bookmark_rounded), label: 'Saved'),
                ],
              ),
            ),
    );
  }
}
