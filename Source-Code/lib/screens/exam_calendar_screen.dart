import 'package:material_ui/material_ui.dart';

import '../models/exam.dart';

class ExamCalendarScreen extends StatefulWidget {
  const ExamCalendarScreen({
    super.key,
    this.exams = sampleGovernmentExams,
  });

  final List<Exam> exams;

  @override
  State<ExamCalendarScreen> createState() => _ExamCalendarScreenState();
}

class _ExamCalendarScreenState extends State<ExamCalendarScreen> {
  late DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final events = <_CalendarEvent>[
      for (final exam in widget.exams)
        if (DateUtils.isSameDay(exam.applicationStartDate, _selectedDate))
          _CalendarEvent(exam: exam, label: 'Applications open'),
      for (final exam in widget.exams)
        if (DateUtils.isSameDay(exam.applicationClosingDate, _selectedDate))
          _CalendarEvent(exam: exam, label: 'Application closes'),
      for (final exam in widget.exams)
        if (DateUtils.isSameDay(exam.examDate, _selectedDate))
          _CalendarEvent(exam: exam, label: 'Exam day'),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Text(
            'Exam calendar',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Review application and exam dates.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: CalendarDatePicker(
              initialDate: _selectedDate,
              firstDate: DateTime(1900),
              lastDate: DateTime(2100, 12, 31),
              currentDate: DateUtils.dateOnly(DateTime.now()),
              onDateChanged: (date) => setState(() => _selectedDate = DateUtils.dateOnly(date)),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Schedule for ${MaterialLocalizations.of(context).formatMediumDate(_selectedDate)}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (events.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.event_busy, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No exams scheduled for this day.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...events.map(
              (event) => Card(
                child: ListTile(
                  leading: Icon(Icons.school_outlined, color: Theme.of(context).colorScheme.primary),
                  title: Text(event.exam.examName),
                  subtitle: Text(event.label),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CalendarEvent {
  const _CalendarEvent({
    required this.exam,
    required this.label,
  });

  final Exam exam;
  final String label;
}
