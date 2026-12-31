import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'models/exam.dart';
import 'screens/dashboard_screen.dart';
import 'screens/exam_calendar_screen.dart';
import 'screens/exam_list_screen.dart';
import 'screens/saved_exams_screen.dart';
import 'screens/splash_screen.dart';
import 'services/deadline_reminder_service.dart';
import 'services/saved_exams_store.dart';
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
  late final SavedExamsStore _savedExams;
  late final DeadlineReminderService _deadlineReminders;
  late Future<void> _appServicesLoad;

  @override
  void initState() {
    super.initState();
    _savedExams = SavedExamsStore();
    _deadlineReminders = DeadlineReminderService();
    _appServicesLoad = _loadAppServices();
    _splashTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _savedExams.dispose();
    _deadlineReminders.dispose();
    super.dispose();
  }

  Future<void> _loadAppServices() async {
    await _savedExams.load();
    await _deadlineReminders.load(
      sampleGovernmentExams,
      isSaved: _savedExams.isSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ExamBeam',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: FutureBuilder<void>(
        future: _appServicesLoad,
        builder: (context, snapshot) {
          if (!_showSplash &&
              snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: Theme.of(context).colorScheme.error,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      const Text('App data could not be loaded.'),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {
                          setState(() {
                            _appServicesLoad = _loadAppServices();
                          });
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          if (_showSplash || snapshot.connectionState != ConnectionState.done) {
            return const ExamBeamSplashScreen();
          }

          final destinations = <Widget>[
            const DashboardScreen(),
            ExamListScreen(
              favorites: _savedExams,
              reminders: _deadlineReminders,
            ),
            const ExamCalendarScreen(),
            SavedExamsScreen(
              favorites: _savedExams,
              reminders: _deadlineReminders,
            ),
          ];
          return Scaffold(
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
          );
        },
      ),
    );
  }
}
