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
      Exam(title: 'Mathematics Final', subject: 'Mathematics', date: DateTime(2027, 3, 12)),
      Exam(title: 'Physics Midterm', subject: 'Physics', date: DateTime(2027, 4, 8)),
    ];

    await tester.pumpWidget(MaterialApp(home: ExamListScreen(exams: exams)));

    expect(find.byType(ExamCard), findsNWidgets(2));
    expect(find.text('Mathematics Final'), findsOneWidget);
    expect(find.text('Physics Midterm'), findsOneWidget);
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
    expect(find.text('0'), findsNWidgets(3));

    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming exams'), findsOneWidget);
    expect(find.text('Your calendar is ready'), findsOneWidget);
    expect(find.text('Exams'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.text('Exams'));
    await tester.pump();
    expect(find.text('Your exams'), findsOneWidget);
    expect(find.text('No exams yet'), findsOneWidget);

    await tester.tap(find.text('Calendar'));
    await tester.pump();
    expect(find.text('Your calendar'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pump();
    expect(find.text('Saved items'), findsOneWidget);
  });
}
