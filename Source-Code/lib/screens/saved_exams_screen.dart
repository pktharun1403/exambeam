import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exam.dart';
import '../services/deadline_reminder_service.dart';
import '../services/saved_exams_store.dart';
import '../widgets/exam_card.dart';
import 'exam_details_screen.dart';

class SavedExamsScreen extends StatefulWidget {
  const SavedExamsScreen({
    super.key,
    required this.favorites,
    required this.reminders,
    this.exams = sampleGovernmentExams,
  });

  final SavedExamsStore favorites;
  final DeadlineReminderService reminders;
  final List<Exam> exams;

  @override
  State<SavedExamsScreen> createState() => _SavedExamsScreenState();
}

class _SavedExamsScreenState extends State<SavedExamsScreen> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.favorites,
      builder: (context, _) {
        final savedExams = widget.favorites.savedExamsFrom(widget.exams);
        final theme = Theme.of(context);
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            children: [
              Text(
                'Saved exams',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${savedExams.length} ${savedExams.length == 1 ? 'favorite' : 'favorites'}',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              if (savedExams.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.bookmark_border_rounded,
                          color: theme.colorScheme.primary,
                          size: 40,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No saved exams yet',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Bookmark an exam to keep it handy here.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...savedExams.map(
                  (exam) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ExamCard(
                      exam: exam,
                      isSaved: true,
                      onBookmarkPressed: () => _toggleFavorite(exam),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ExamDetailsScreen(
                            exam: exam,
                            reminders: widget.reminders,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _toggleFavorite(Exam exam) async {
    try {
      final saved = await widget.favorites.toggle(exam);
      if (!saved && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not update saved exams. Please try again.'),
          ),
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not update saved exams: ${error.message ?? "Storage error."}',
            ),
          ),
        );
      }
    }
  }
}
