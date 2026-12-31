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
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _selectedDate = _today;
  late DateTime _displayedMonth = DateTime(_today.year, _today.month);

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final events = _eventsForSelectedDate();
    final firstDayOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month);
    final leadingDays = (firstDayOfMonth.weekday % 7 - localizations.firstDayOfWeekIndex + 7) % 7;
    final daysInMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final cellCount = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;
    final weekdays = List.generate(
      7,
      (index) => localizations.narrowWeekdays[(localizations.firstDayOfWeekIndex + index) % 7],
    );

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
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Previous month',
                        onPressed: _canShowPreviousMonth ? () => _changeMonth(-1) : null,
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            localizations.formatMonthYear(_displayedMonth),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next month',
                        onPressed: _canShowNextMonth ? () => _changeMonth(1) : null,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                  Row(
                    children: weekdays
                        .map(
                          (weekday) => Expanded(
                            child: Center(
                              child: Text(
                                weekday,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 4),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cellCount,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      childAspectRatio: 1,
                    ),
                    itemBuilder: (context, index) {
                      final day = index - leadingDays + 1;
                      if (day < 1 || day > daysInMonth) {
                        return const SizedBox.shrink();
                      }

                      final date = DateTime(_displayedMonth.year, _displayedMonth.month, day);
                      final isSelected = DateUtils.isSameDay(date, _selectedDate);
                      final isToday = DateUtils.isSameDay(date, _today);
                      final hasDeadline = _isApplicationDeadline(date);
                      final colors = Theme.of(context).colorScheme;
                      final deadlineKey = 'deadline-${date.year}-${date.month}-${date.day}';

                      return Tooltip(
                        message: hasDeadline
                            ? '${localizations.formatMediumDate(date)}, application deadline'
                            : localizations.formatMediumDate(date),
                        child: InkWell(
                          key: ValueKey('calendar-day-${date.year}-${date.month}-${date.day}'),
                          customBorder: const CircleBorder(),
                          onTap: () => setState(() => _selectedDate = date),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colors.primary
                                      : isToday
                                          ? colors.primaryContainer
                                          : Colors.transparent,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '$day',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: isSelected ? colors.onPrimary : colors.onSurface,
                                        fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.normal,
                                      ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                key: hasDeadline ? ValueKey(deadlineKey) : null,
                                width: 4,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: hasDeadline
                                      ? isSelected
                                          ? colors.onPrimary
                                          : colors.primary
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Text('Application deadline', style: Theme.of(context).textTheme.labelMedium),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Schedule for ${localizations.formatMediumDate(_selectedDate)}',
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
                        widget.exams.isEmpty
                            ? 'No exams have been added to the calendar yet.'
                            : 'No exams scheduled for this day.',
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

  bool get _canShowPreviousMonth => _displayedMonth.year > 1900 || _displayedMonth.month > 1;

  bool get _canShowNextMonth => _displayedMonth.year < 2100 || _displayedMonth.month < 12;

  void _changeMonth(int offset) {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + offset);
      _selectedDate = _displayedMonth;
    });
  }

  bool _isApplicationDeadline(DateTime date) {
    return widget.exams.any((exam) => DateUtils.isSameDay(exam.applicationClosingDate, date));
  }

  List<_CalendarEvent> _eventsForSelectedDate() {
    return [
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
