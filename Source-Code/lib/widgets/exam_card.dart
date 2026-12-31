import 'package:material_ui/material_ui.dart';

import '../models/exam.dart';

class ExamCard extends StatelessWidget {
  const ExamCard({
    super.key,
    required this.exam,
    this.onTap,
    this.isSaved = false,
    this.onBookmarkPressed,
    this.isBookmarkBusy = false,
  });

  final Exam exam;
  final VoidCallback? onTap;
  final bool isSaved;
  final VoidCallback? onBookmarkPressed;
  final bool isBookmarkBusy;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.school_outlined, color: colors.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exam.examName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          exam.category,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isBookmarkBusy
                        ? 'Updating bookmark'
                        : isSaved
                            ? 'Remove bookmark'
                            : 'Save bookmark',
                    onPressed: isBookmarkBusy ? null : onBookmarkPressed,
                    icon: isBookmarkBusy
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.primary,
                            ),
                          )
                        : Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: colors.primary,
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Department',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(exam.department, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 16),
              _ExamDateField(label: 'Application start date', date: exam.applicationStartDate),
              const SizedBox(height: 12),
              _ExamDateField(label: 'Closing date', date: exam.applicationClosingDate),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExamDateField extends StatelessWidget {
  const _ExamDateField({
    required this.label,
    required this.date,
  });

  final String label;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final value = date;
    final dateLabel = value == null ? 'Not announced' : MaterialLocalizations.of(context).formatMediumDate(value);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.calendar_today_outlined, size: 18, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Text(dateLabel, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
