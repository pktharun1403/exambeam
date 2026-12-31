import 'package:material_ui/material_ui.dart';

import '../models/exam.dart';

class ExamDetailsScreen extends StatelessWidget {
  const ExamDetailsScreen({
    super.key,
    required this.exam,
  });

  final Exam exam;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exam details')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Text(
              exam.examName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              '${exam.category}, ${exam.department}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            _DetailSection(
              title: 'Vacancies',
              icon: Icons.groups_outlined,
              child: Text(
                exam.vacancies == null ? 'Not announced' : '${exam.vacancies} vacancies',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 16),
            _DetailSection(
              title: 'Eligibility',
              icon: Icons.verified_user_outlined,
              child: Text(
                exam.eligibility ?? 'Refer to the official notification for current eligibility requirements.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 16),
            _DetailSection(
              title: 'Important dates',
              icon: Icons.event_outlined,
              child: Column(
                children: [
                  _ImportantDateRow(label: 'Application start date', date: exam.applicationStartDate),
                  const SizedBox(height: 16),
                  _ImportantDateRow(label: 'Closing date', date: exam.applicationClosingDate),
                  const SizedBox(height: 16),
                  _ImportantDateRow(label: 'Exam date', date: exam.examDate),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 10),
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _ImportantDateRow extends StatelessWidget {
  const _ImportantDateRow({
    required this.label,
    required this.date,
  });

  final String label;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final value = date;
    final dateLabel = value == null ? 'Not announced' : MaterialLocalizations.of(context).formatMediumDate(value);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        const SizedBox(width: 12),
        Text(dateLabel, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
