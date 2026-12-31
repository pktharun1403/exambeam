import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:exambeam/app.dart';
import 'package:exambeam/models/exam.dart';
import 'package:exambeam/screens/dashboard_screen.dart';
import 'package:exambeam/screens/exam_calendar_screen.dart';
import 'package:exambeam/screens/exam_details_screen.dart';
import 'package:exambeam/screens/exam_list_screen.dart';
import 'package:exambeam/screens/saved_exams_screen.dart';
import 'package:exambeam/services/deadline_reminder_service.dart';
import 'package:exambeam/services/saved_exams_store.dart';
import 'package:exambeam/theme/app_theme.dart';
import 'package:exambeam/widgets/exam_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDeadlineReminderService extends DeadlineReminderService {
  int? selectedDays;

  @override
  bool get supportsScheduledReminders => true;

  @override
  int? daysBefore(Exam exam) => selectedDays;

  @override
  Future<bool> setReminder(Exam exam, int? daysBefore) async {
    selectedDays = daysBefore;
    notifyListeners();
    return true;
  }
}

Widget _examList({List<Exam> exams = sampleGovernmentExams}) {
  return MaterialApp(
    home: ExamListScreen(
      exams: exams,
      favorites: SavedExamsStore(),
      reminders: DeadlineReminderService(),
    ),
  );
}

void main() {
  test('light theme uses a red Material 3 palette on white', () {
    final theme = AppTheme.light;

    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary.red, greaterThan(theme.colorScheme.primary.green));
    expect(theme.scaffoldBackgroundColor, Colors.white);
    expect(theme.cardTheme.color, Colors.white);
  });

  testWidgets('exam list renders an ExamCard for each exam', (tester) async {
    final exams = [
      Exam(
        examName: 'Mathematics Final',
        category: 'Mathematics',
        department: 'Example Department',
        applicationStartDate: DateTime(2027, 3, 12),
        applicationClosingDate: DateTime(2027, 3, 24),
      ),
      Exam(
        examName: 'Physics Midterm',
        category: 'Physics',
        department: 'Example Department',
        applicationStartDate: DateTime(2027, 4, 8),
        applicationClosingDate: DateTime(2027, 4, 18),
      ),
    ];

    await tester.pumpWidget(_examList(exams: exams));

    expect(find.byType(ExamCard), findsNWidgets(2));
    expect(find.text('Mathematics Final'), findsOneWidget);
    expect(find.text('Physics Midterm'), findsOneWidget);
    expect(find.text('Department'), findsNWidgets(2));
    expect(find.text('Application start date'), findsNWidgets(2));
    expect(find.text('Closing date'), findsNWidgets(2));
    expect(find.text('Example Department'), findsNWidgets(2));
  });

  testWidgets('exam list shows sample government exams by default', (tester) async {
    await tester.pumpWidget(_examList());

    expect(find.text('Sample government exams'), findsOneWidget);
    expect(find.text('Civil Services Examination'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('Combined Graduate Level (CGL)'), findsOneWidget);
  });

  testWidgets('exam search filters by name and can be cleared', (tester) async {
    await tester.pumpWidget(_examList());

    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'SSC');
    await tester.pumpAndSettle();
    expect(find.text('No matching exams'), findsOneWidget);

    await tester.enterText(searchField, 'cGl');
    await tester.pumpAndSettle();
    expect(find.text('Combined Graduate Level (CGL)'), findsOneWidget);
    expect(find.text('Civil Services Examination'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Civil Services Examination'), findsOneWidget);
    expect(find.text('Combined Graduate Level (CGL)'), findsOneWidget);
  });

  testWidgets('category filters show matching exams and state government empty state', (tester) async {
    await tester.pumpWidget(_examList());

    await tester.tap(find.widgetWithText(ChoiceChip, 'UPSC'));
    await tester.pumpAndSettle();
    expect(find.text('Civil Services Examination'), findsOneWidget);
    expect(find.text('Combined Graduate Level (CGL)'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'SSC'));
    await tester.pumpAndSettle();
    expect(find.text('Combined Graduate Level (CGL)'), findsOneWidget);
    expect(find.text('Civil Services Examination'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Banking'));
    await tester.pumpAndSettle();
    expect(find.text('IBPS Probationary Officer (PO)'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Railway'));
    await tester.pumpAndSettle();
    expect(find.text('Non-Technical Popular Categories (NTPC)'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'State Government'));
    await tester.pumpAndSettle();
    expect(find.text('No exams in State Government'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('Civil Services Examination'), findsOneWidget);
  });

  testWidgets('status filters match application and exam dates', (tester) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final exams = [
      Exam(
        examName: 'Open Application Exam',
        category: 'UPSC',
        department: 'Department A',
        applicationStartDate: today,
        applicationClosingDate: today.add(const Duration(days: 2)),
      ),
      Exam(
        examName: 'Upcoming Exam',
        category: 'SSC',
        department: 'Department B',
        examDate: today.add(const Duration(days: 5)),
      ),
      Exam(
        examName: 'Closed Application Exam',
        category: 'Banking',
        department: 'Department C',
        applicationClosingDate: today.subtract(const Duration(days: 1)),
      ),
    ];

    await tester.pumpWidget(_examList(exams: exams));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Open applications'));
    await tester.pumpAndSettle();
    expect(find.text('Open Application Exam'), findsOneWidget);
    expect(find.text('Upcoming Exam'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Upcoming exams'));
    await tester.pumpAndSettle();
    expect(find.text('Upcoming Exam'), findsOneWidget);
    expect(find.text('Open Application Exam'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Closed applications'));
    await tester.pumpAndSettle();
    expect(find.text('Closed Application Exam'), findsOneWidget);
    expect(find.text('Upcoming Exam'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All statuses'));
    await tester.pumpAndSettle();
    expect(find.text('3 exams available across all categories.'), findsOneWidget);
  });

  testWidgets('exam card shows placeholders for unknown application dates', (tester) async {
    const exam = Exam(
      examName: 'Sample Exam',
      category: 'UPSC',
      department: 'Example Department',
    );

    await tester.pumpWidget(_examList(exams: [exam]));

    expect(find.text('Department'), findsOneWidget);
    expect(find.text('Example Department'), findsOneWidget);
    expect(find.text('Application start date'), findsOneWidget);
    expect(find.text('Closing date'), findsOneWidget);
    expect(find.text('Not announced'), findsNWidgets(2));
  });

  testWidgets('tapping an exam opens its details', (tester) async {
    const exam = Exam(
      examName: 'Civil Services Examination',
      category: 'UPSC',
      department: 'Union Public Service Commission (UPSC)',
    );

    await tester.pumpWidget(_examList(exams: [exam]));

    await tester.tap(find.text('Civil Services Examination'));
    await tester.pumpAndSettle();

    expect(find.text('Exam details'), findsOneWidget);
    expect(find.text('Vacancies'), findsOneWidget);
    expect(find.text('Not announced'), findsNWidgets(4));
    expect(find.text('Eligibility'), findsOneWidget);
    expect(find.text('Refer to the official notification for current eligibility requirements.'), findsOneWidget);
    expect(find.text('Important dates'), findsOneWidget);
    expect(find.text('Application start date'), findsOneWidget);
    expect(find.text('Closing date'), findsOneWidget);
    expect(find.text('Exam date'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Sample government exams'), findsOneWidget);
  });

  testWidgets('exam details show supplied vacancy, eligibility, and dates', (tester) async {
    final exam = Exam(
      examName: 'Sample Exam',
      category: 'UPSC',
      department: 'Example Department',
      vacancies: 120,
      eligibility: 'Graduate degree required',
      applicationStartDate: DateTime(2027, 3, 12),
      applicationClosingDate: DateTime(2027, 3, 24),
      examDate: DateTime(2027, 6, 1),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ExamDetailsScreen(
          exam: exam,
          favorites: SavedExamsStore(),
          reminders: DeadlineReminderService(),
        ),
      ),
    );

    final localizations = MaterialLocalizations.of(tester.element(find.text('Important dates')));
    expect(find.text('120 vacancies'), findsOneWidget);
    expect(find.text('Graduate degree required'), findsOneWidget);
    expect(find.text(localizations.formatMediumDate(DateTime(2027, 3, 12))), findsOneWidget);
    expect(find.text(localizations.formatMediumDate(DateTime(2027, 3, 24))), findsOneWidget);
    expect(find.text(localizations.formatMediumDate(DateTime(2027, 6, 1))), findsOneWidget);
  });

  test('sample exams cover UPSC, SSC, banking, and railway categories', () {
    final categories = sampleGovernmentExams.map((exam) => exam.category).toSet();

    expect(categories, containsAll(['UPSC', 'SSC', 'Banking', 'Railway']));
  });

  test('deadline reminders calculate the requested lead days at 9 AM', () {
    final deadline = DateTime(2027, 3, 12);

    expect(getDeadlineReminderTime(deadline, 7), DateTime(2027, 3, 5, 9));
    expect(getDeadlineReminderTime(deadline, 3), DateTime(2027, 3, 9, 9));
    expect(getDeadlineReminderTime(deadline, 1), DateTime(2027, 3, 11, 9));
  });

  test('saved deadline reminders restore only for saved exams with future times', () async {
    final now = DateTime.now();
    final activeExam = Exam(
      examName: 'Active Reminder',
      category: 'UPSC',
      department: 'Department A',
      applicationClosingDate: now.add(const Duration(days: 20)),
    );
    final expiredReminderExam = Exam(
      examName: 'Expired Reminder',
      category: 'SSC',
      department: 'Department B',
      applicationClosingDate: now.add(const Duration(days: 2)),
    );
    final unsavedExam = Exam(
      examName: 'Unsaved Reminder',
      category: 'Banking',
      department: 'Department C',
      applicationClosingDate: now.add(const Duration(days: 20)),
    );
    String keyFor(Exam exam) =>
        'deadline_reminder_days_${Uri.encodeComponent(exam.examName)}';
    SharedPreferences.setMockInitialValues({
      keyFor(activeExam): 3,
      keyFor(expiredReminderExam): 7,
      keyFor(unsavedExam): 1,
    });
    final previousPlatform = debugDefaultTargetPlatformOverride;
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    final reminders = DeadlineReminderService();
    try {
      await reminders.load(
        [activeExam, expiredReminderExam, unsavedExam],
        isSaved: (exam) => exam != unsavedExam,
      );

      expect(reminders.daysBefore(activeExam), 3);
      expect(reminders.daysBefore(expiredReminderExam), isNull);
      expect(reminders.daysBefore(unsavedExam), isNull);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getInt(keyFor(expiredReminderExam)), isNull);
      expect(preferences.getInt(keyFor(unsavedExam)), isNull);
    } finally {
      reminders.dispose();
      debugDefaultTargetPlatformOverride = previousPlatform;
    }
  });

  testWidgets('exam details offer reminder choices for an announced deadline', (tester) async {
    final reminders = _FakeDeadlineReminderService();
    final favorites = SavedExamsStore();
    final exam = Exam(
      examName: 'Upcoming Application',
      category: 'UPSC',
      department: 'Example Department',
      applicationClosingDate: DateTime.now().add(const Duration(days: 20)),
    );
    await favorites.toggle(exam);

    await tester.pumpWidget(
      MaterialApp(
        home: ExamDetailsScreen(
          exam: exam,
          favorites: favorites,
          reminders: reminders,
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('7 days before'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Deadline reminders'), findsOneWidget);
    expect(find.text('Choose one reminder time: 9:00 AM local time.'), findsOneWidget);
    expect(find.text('7 days before'), findsOneWidget);
    expect(find.text('3 days before'), findsOneWidget);
    expect(find.text('1 day before'), findsOneWidget);
    expect(find.text('No reminder'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, '7 days before'));
    await tester.pumpAndSettle();
    expect(reminders.daysBefore(exam), 7);
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '7 days before')).selected,
      isTrue,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'No reminder'));
    await tester.pumpAndSettle();
    expect(reminders.daysBefore(exam), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    favorites.dispose();
    reminders.dispose();
  });

  testWidgets('unsaved exams cannot schedule deadline reminders', (tester) async {
    final exam = Exam(
      examName: 'Unbookmarked Exam',
      category: 'UPSC',
      department: 'Example Department',
      applicationClosingDate: DateTime.now().add(const Duration(days: 20)),
    );
    final favorites = SavedExamsStore();
    final reminders = DeadlineReminderService();

    await tester.pumpWidget(
      MaterialApp(
        home: ExamDetailsScreen(
          exam: exam,
          favorites: favorites,
          reminders: reminders,
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('7 days before'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Save this exam to enable deadline reminders.'), findsOneWidget);
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '7 days before')).onSelected,
      isNull,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    favorites.dispose();
    reminders.dispose();
  });

  testWidgets('bookmarks persist and appear in the Saved tab', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final favorites = SavedExamsStore();
    final reminders = DeadlineReminderService();
    await favorites.load();
    final exam = sampleGovernmentExams.first;

    await tester.pumpWidget(
      MaterialApp(
        home: ExamListScreen(favorites: favorites, reminders: reminders),
      ),
    );
    await tester.tap(find.byTooltip('Save bookmark').first);
    await tester.pumpAndSettle();

    expect(favorites.isSaved(exam), isTrue);
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);

    final reloadedFavorites = SavedExamsStore();
    await reloadedFavorites.load();
    expect(reloadedFavorites.isSaved(exam), isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: SavedExamsScreen(favorites: favorites, reminders: reminders),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Saved exams'), findsOneWidget);
    expect(find.text(exam.examName), findsOneWidget);

    await tester.tap(find.byTooltip('Remove bookmark'));
    await tester.pumpAndSettle();
    expect(find.text('No saved exams yet'), findsOneWidget);

    final removedFavorites = SavedExamsStore();
    await removedFavorites.load();
    expect(removedFavorites.isSaved(exam), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    removedFavorites.dispose();
    reloadedFavorites.dispose();
    favorites.dispose();
    reminders.dispose();
  });

  test('upcoming application deadlines are sorted by closing date', () {
    final today = DateTime(2027, 1, 1);
    final exams = [
      Exam(
        examName: 'Later Exam',
        category: 'UPSC',
        department: 'Department A',
        applicationClosingDate: today.add(const Duration(days: 10)),
      ),
      Exam(
        examName: 'Past Exam',
        category: 'SSC',
        department: 'Department B',
        applicationClosingDate: today.subtract(const Duration(days: 1)),
      ),
      Exam(
        examName: 'Sooner Exam',
        category: 'Railway',
        department: 'Department C',
        applicationClosingDate: today.add(const Duration(days: 2)),
      ),
    ];

    final deadlines = getUpcomingApplicationDeadlines(exams, today);

    expect(
      deadlines.map((deadline) => deadline.exam.examName),
      orderedEquals(['Sooner Exam', 'Later Exam']),
    );
  });

  testWidgets('dashboard deadlines show days remaining', (tester) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final exams = [
      Exam(
        examName: 'Today Deadline',
        category: 'UPSC',
        department: 'Department A',
        applicationClosingDate: today,
      ),
      Exam(
        examName: 'Tomorrow Deadline',
        category: 'SSC',
        department: 'Department B',
        applicationClosingDate: today.add(const Duration(days: 1)),
      ),
    ];

    await tester.pumpWidget(MaterialApp(home: DashboardScreen(exams: exams)));
    await tester.scrollUntilVisible(
      find.text('Due today'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Today Deadline'), findsOneWidget);
    expect(find.text('Due today'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('1 day remaining'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Tomorrow Deadline'), findsOneWidget);
    expect(find.text('1 day remaining'), findsOneWidget);
  });

  testWidgets('dashboard counts only currently open applications', (tester) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final exams = [
      Exam(
        examName: 'Open Exam',
        category: 'UPSC',
        department: 'Department A',
        applicationStartDate: today,
        applicationClosingDate: today.add(const Duration(days: 1)),
      ),
      Exam(
        examName: 'Future Application',
        category: 'SSC',
        department: 'Department B',
        applicationStartDate: today.add(const Duration(days: 1)),
        applicationClosingDate: today.add(const Duration(days: 2)),
      ),
      Exam(
        examName: 'Closed Application',
        category: 'Banking',
        department: 'Department C',
        applicationStartDate: today.subtract(const Duration(days: 2)),
        applicationClosingDate: today.subtract(const Duration(days: 1)),
      ),
    ];

    await tester.pumpWidget(MaterialApp(home: DashboardScreen(exams: exams)));

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-open-applications')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('dashboard shows an empty state when there are no exams', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen(exams: [])));
    await tester.scrollUntilVisible(
      find.text('No exams yet'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('No exams yet'), findsOneWidget);
    expect(find.text('No upcoming deadlines'), findsNothing);
  });

  testWidgets('exam list shows an empty state when given no exams', (tester) async {
    await tester.pumpWidget(_examList(exams: []));

    expect(find.text('No exams yet'), findsOneWidget);
  });

  testWidgets('calendar shows events for the selected date', (tester) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final exam = Exam(
      examName: 'Today Exam',
      category: 'UPSC',
      department: 'Example Department',
      applicationStartDate: today,
      applicationClosingDate: today,
    );

    await tester.pumpWidget(MaterialApp(home: ExamCalendarScreen(exams: [exam])));

    expect(find.byType(GridView), findsOneWidget);
    expect(
      find.byKey(ValueKey('deadline-${today.year}-${today.month}-${today.day}')),
      findsOneWidget,
    );
    expect(find.text('Application deadline'), findsOneWidget);
    expect(find.text('Today Exam'), findsOneWidget);
    expect(find.text('Applications open'), findsOneWidget);
    expect(find.text('Application closes'), findsOneWidget);
  });

  testWidgets('calendar explains when no exams have been added', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExamCalendarScreen(exams: [])));
    await tester.scrollUntilVisible(
      find.text('No exams have been added to the calendar yet.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(
      find.text('No exams have been added to the calendar yet.'),
      findsOneWidget,
    );
  });

  testWidgets('calendar navigates months and selects dated exams', (tester) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final nextMonth = DateTime(today.year, today.month + 1);
    final exam = Exam(
      examName: 'Next Month Exam',
      category: 'UPSC',
      department: 'Example Department',
      applicationStartDate: nextMonth,
      applicationClosingDate: nextMonth,
    );

    await tester.pumpWidget(MaterialApp(home: ExamCalendarScreen(exams: [exam])));

    final localizations =
        MaterialLocalizations.of(tester.element(find.text('Exam calendar')));
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text(localizations.formatMonthYear(nextMonth)), findsOneWidget);
    expect(
      find.byKey(
        ValueKey(
          'deadline-${nextMonth.year}-${nextMonth.month}-${nextMonth.day}',
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(
        ValueKey(
          'calendar-day-${nextMonth.year}-${nextMonth.month}-${nextMonth.day}',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Schedule for ${localizations.formatMediumDate(nextMonth)}'),
      findsOneWidget,
    );
    expect(find.text('Next Month Exam'), findsOneWidget);
    expect(find.text('Applications open'), findsOneWidget);
    expect(find.text('Application closes'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(
      find.text(localizations.formatMonthYear(DateTime(today.year, today.month))),
      findsOneWidget,
    );
  });

  testWidgets('App shell renders navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ExamBeamApp());

    expect(find.text('ExamBeam'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_rounded), findsOneWidget);
    expect(find.text('Your exam planner'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    expect(find.text('Welcome to ExamBeam'), findsOneWidget);
    expect(find.text('Total Exams'), findsOneWidget);
    expect(find.text('Open Applications'), findsOneWidget);
    expect(find.text('Upcoming Deadlines'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));

    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming application deadlines'), findsOneWidget);
    expect(find.text('No upcoming deadlines'), findsOneWidget);
    expect(find.text('Exams'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.text('Exams'));
    await tester.pump();
    expect(find.text('Sample government exams'), findsOneWidget);
    expect(find.text('Civil Services Examination'), findsOneWidget);

    await tester.tap(find.text('Calendar'));
    await tester.pump();
    expect(find.text('Exam calendar'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pump();
    expect(find.text('No saved exams yet'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pump();
    expect(find.text('Welcome to ExamBeam'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
  });

  testWidgets('main screens render at narrow, breakpoint, and wide widths', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final favorites = SavedExamsStore();
    final reminders = DeadlineReminderService();
    final exams = [
      Exam(
        examName: 'Civil Services Examination',
        category: 'UPSC',
        department: 'Union Public Service Commission',
        applicationStartDate: DateTime(2027, 3, 12),
        applicationClosingDate: DateTime(2027, 3, 24),
        examDate: DateTime(2027, 6, 1),
        vacancies: 120,
        eligibility: 'Graduate degree required',
      ),
    ];
    final pages = <String, Widget Function()>{
      'Dashboard': () => DashboardScreen(exams: exams),
      'Exam list': () => ExamListScreen(
            favorites: favorites,
            reminders: reminders,
            exams: exams,
          ),
      'Calendar': () => ExamCalendarScreen(exams: exams),
      'Saved exams': () => SavedExamsScreen(
            favorites: favorites,
            reminders: reminders,
            exams: exams,
          ),
      'Exam details': () => ExamDetailsScreen(
            exam: exams.single,
            favorites: favorites,
            reminders: reminders,
          ),
      'App shell': () => const ExamBeamApp(),
    };
    const sizes = [
      Size(320, 568),
      Size(599, 900),
      Size(600, 900),
      Size(1024, 768),
    ];
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(favorites.dispose);
    addTearDown(reminders.dispose);

    for (final size in sizes) {
      tester.view.physicalSize = size;
      for (final entry in pages.entries) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: entry.value(),
          ),
        );
        if (entry.key == 'App shell') {
          await tester.pump(const Duration(seconds: 2));
        }
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '${entry.key} should fit a ${size.width}x${size.height} viewport.',
        );
      }
    }
  });
}
