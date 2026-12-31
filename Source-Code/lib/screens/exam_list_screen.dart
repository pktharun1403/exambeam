import 'package:material_ui/material_ui.dart';

import '../models/exam.dart';
import '../widgets/exam_card.dart';
import 'exam_details_screen.dart';

class ExamListScreen extends StatelessWidget {
  const ExamListScreen({
    super.key,
    this.exams = sampleGovernmentExams,
  });

  final List<Exam> exams;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Text(
            'Sample government exams',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            '${exams.length} ${exams.length == 1 ? 'exam' : 'exams'} across UPSC, SSC, banking, and railway recruitment.',
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          if (exams.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.event_note_outlined, color: theme.colorScheme.primary, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      'No exams yet',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your scheduled exams will appear here.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          else
            ...exams.map(
              (exam) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ExamCard(
                  exam: exam,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ExamDetailsScreen(exam: exam),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
