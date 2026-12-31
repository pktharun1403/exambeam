import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:exambeam/app.dart';
import 'package:exambeam/models/exam.dart';
import 'package:exambeam/screens/exam_list_screen.dart';
import 'package:exambeam/theme/app_theme.dart';
import 'package:exambeam/widgets/exam_card.dart';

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

    await tester.pumpWidget(MaterialApp(home: ExamListScreen(exams: exams)));

    expect(find.byType(ExamCard), findsNWidgets(2));
    expect(find.text('Mathematics Final'), findsOneWidget);
    expect(find.text('Physics Midterm'), findsOneWidget);
    expect(find.text('Department'), findsNWidgets(2));
    expect(find.text('Application start date'), findsNWidgets(2));
    expect(find.text('Closing date'), findsNWidgets(2));
    expect(find.text('Example Department'), findsNWidgets(2));
  });

  testWidgets('exam list shows sample government exams by default', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExamListScreen()));

    expect(find.text('Sample government exams'), findsOneWidget);
    expect(find.text('Civil Services Examination'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('Combined Graduate Level (CGL)'), findsOneWidget);
  });

  testWidgets('exam card shows placeholders for unknown application dates', (tester) async {
    const exam = Exam(
      examName: 'Sample Exam',
      category: 'UPSC',
      department: 'Example Department',
    );

    await tester.pumpWidget(const MaterialApp(home: ExamListScreen(exams: [exam])));

    expect(find.text('Department'), findsOneWidget);
    expect(find.text('Example Department'), findsOneWidget);
    expect(find.text('Application start date'), findsOneWidget);
    expect(find.text('Closing date'), findsOneWidget);
    expect(find.text('Not announced'), findsNWidgets(2));
  });

  test('sample exams cover UPSC, SSC, banking, and railway categories', () {
    final categories = sampleGovernmentExams.map((exam) => exam.category).toSet();

    expect(categories, containsAll(['UPSC', 'SSC', 'Banking', 'Railway (RRB)']));
  });

  testWidgets('exam list shows an empty state when given no exams', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExamListScreen(exams: [])));

    expect(find.text('No exams yet'), findsOneWidget);
  });

  testWidgets('App shell renders navigation', (tester) async {
    await tester.pumpWidget(const ExamBeamApp());

    expect(find.text('ExamBeam'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_rounded), findsOneWidget);
    expect(find.text('Your exam planner'), findsOneWidget);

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

    expect(find.text('Upcoming exams'), findsOneWidget);
    expect(find.text('No dates listed yet'), findsOneWidget);
    expect(find.text('Exams'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.text('Exams'));
    await tester.pump();
    expect(find.text('Sample government exams'), findsOneWidget);
    expect(find.text('Civil Services Examination'), findsOneWidget);

    await tester.tap(find.text('Calendar'));
    await tester.pump();
    expect(find.text('Your calendar'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pump();
    expect(find.text('Saved items'), findsOneWidget);
  });
}
