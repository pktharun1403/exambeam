import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exam.dart';
import '../services/deadline_reminder_service.dart';
import '../services/saved_exams_store.dart';

class ExamDetailsScreen extends StatefulWidget {
  const ExamDetailsScreen({
    super.key,
    required this.exam,
    required this.favorites,
    required this.reminders,
  });

  final Exam exam;
  final SavedExamsStore favorites;
  final DeadlineReminderService reminders;

  @override
  State<ExamDetailsScreen> createState() => _ExamDetailsScreenState();
}

class _ExamDetailsScreenState extends State<ExamDetailsScreen> {
  bool _isUpdatingReminder = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exam details')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Text(
              widget.exam.examName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.exam.category}, ${widget.exam.department}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            _DetailSection(
              title: 'Vacancies',
              icon: Icons.groups_outlined,
              child: Text(
                widget.exam.vacancies == null
                    ? 'Not announced'
                    : '${widget.exam.vacancies} vacancies',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 16),
            _DetailSection(
              title: 'Eligibility',
              icon: Icons.verified_user_outlined,
              child: Text(
                widget.exam.eligibility ??
                    'Refer to the official notification for current eligibility requirements.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 16),
            _DetailSection(
              title: 'Important dates',
              icon: Icons.event_outlined,
              child: Column(
                children: [
                  _ImportantDateRow(
                    label: 'Application start date',
                    date: widget.exam.applicationStartDate,
                  ),
                  const SizedBox(height: 16),
                  _ImportantDateRow(
                    label: 'Closing date',
                    date: widget.exam.applicationClosingDate,
                  ),
                  const SizedBox(height: 16),
                  _ImportantDateRow(label: 'Exam date', date: widget.exam.examDate),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _DeadlineReminderSection(
              exam: widget.exam,
              isSaved: widget.favorites.isSaved(widget.exam),
              reminders: widget.reminders,
              isBusy: _isUpdatingReminder,
              onReminderChanged: _setReminder,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setReminder(int? daysBefore) async {
    if (_isUpdatingReminder) {
      return;
    }
    setState(() => _isUpdatingReminder = true);
    try {
      final scheduled = await widget.reminders.setReminder(
        widget.exam,
        daysBefore,
      );
      if (!scheduled && mounted) {
        _showReminderMessage(
          'Notification permission is required to schedule reminders.',
        );
      }
    } on StateError catch (error) {
      if (mounted) {
        _showReminderMessage(error.message.toString());
      }
    } on UnsupportedError catch (error) {
      if (mounted) {
        _showReminderMessage(error.message.toString());
      }
    } on PlatformException catch (error) {
      if (mounted) {
        _showReminderMessage(
          'Could not schedule the reminder: ${error.message ?? "Notification error."}',
        );
      }
    } on MissingPluginException {
      if (mounted) {
        _showReminderMessage('Notifications are unavailable on this device.');
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingReminder = false);
      }
    }
  }

  void _showReminderMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _DeadlineReminderSection extends StatelessWidget {
  const _DeadlineReminderSection({
    required this.exam,
    required this.isSaved,
    required this.reminders,
    required this.isBusy,
    required this.onReminderChanged,
  });

  final Exam exam;
  final bool isSaved;
  final DeadlineReminderService reminders;
  final bool isBusy;
  final ValueChanged<int?> onReminderChanged;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: reminders,
      builder: (context, _) {
        final closingDate = exam.applicationClosingDate;
        final canSchedule = isSaved &&
            closingDate != null &&
            reminders.supportsScheduledReminders;
        final selectedDays = reminders.daysBefore(exam);
        return _DetailSection(
          title: 'Deadline reminders',
          icon: Icons.notifications_active_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose one reminder time: 9:00 AM local time.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              if (!isSaved)
                Text(
                  'Save this exam to enable deadline reminders.',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else if (closingDate == null)
                Text(
                  'Reminder options will be available once a closing date is announced.',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else if (!reminders.supportsScheduledReminders)
                Text(
                  'Scheduled reminders are available in the Android app, not in a web browser.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const SizedBox(height: 12),
              if (isBusy)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 10),
                      Text('Updating reminder...'),
                    ],
                  ),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('No reminder'),
                    selected: selectedDays == null,
                    onSelected: isSaved && selectedDays != null && !isBusy
                        ? (_) => onReminderChanged(null)
                        : null,
                  ),
                  ...reminderLeadDays.map((days) {
                    final available = isSaved &&
                        reminders.supportsScheduledReminders &&
                        closingDate != null &&
                        getDeadlineReminderTime(closingDate, days)
                            .isAfter(DateTime.now());
                    return ChoiceChip(
                      label: Text('$days ${days == 1 ? 'day' : 'days'} before'),
                      selected: selectedDays == days,
                      onSelected: available &&
                              selectedDays != days &&
                              !isBusy
                          ? (_) => onReminderChanged(days)
                          : null,
                    );
                  }),
                ],
              ),
            ],
          ),
        );
      },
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
