import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:exambeam/app.dart';
import 'package:exambeam/theme/app_theme.dart';

void main() {
  test('light theme uses a red Material 3 palette on white', () {
    final theme = AppTheme.light;

    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary.red, greaterThan(theme.colorScheme.primary.green));
    expect(theme.scaffoldBackgroundColor, Colors.white);
    expect(theme.cardTheme.color, Colors.white);
  });

  testWidgets('App shell renders navigation', (tester) async {
    await tester.pumpWidget(const ExamBeamApp());

    expect(find.text('ExamBeam'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_rounded), findsOneWidget);
    expect(find.text('Your exam planner'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    expect(find.text('Welcome to ExamBeam'), findsOneWidget);
    expect(find.text('Upcoming exams'), findsOneWidget);
    expect(find.text('Your calendar is ready'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
