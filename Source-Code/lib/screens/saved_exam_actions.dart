import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exam.dart';
import '../services/deadline_reminder_service.dart';
import '../services/saved_exams_store.dart';

Future<void> toggleSavedExam({
  required BuildContext context,
  required Exam exam,
  required SavedExamsStore favorites,
  required DeadlineReminderService reminders,
}) async {
  final wasSaved = favorites.isSaved(exam);
  final previousReminderDays = reminders.daysBefore(exam);
  var reminderMayNeedRestore = false;

  try {
    if (wasSaved && previousReminderDays != null) {
      reminderMayNeedRestore = true;
      await reminders.setReminder(exam, null);
    }

    final updated = await favorites.toggle(exam);
    if (!updated) {
      if (reminderMayNeedRestore) {
        await _restoreReminder(
          context,
          exam,
          previousReminderDays!,
          reminders,
        );
      }
      _showMessage(context, 'Could not update saved exams. Please try again.');
    }
  } on PlatformException catch (error) {
    if (reminderMayNeedRestore) {
      await _restoreReminder(
        context,
        exam,
        previousReminderDays!,
        reminders,
      );
    }
    _showMessage(
      context,
      'Could not update saved exams: ${error.message ?? "Storage error."}',
    );
  } on MissingPluginException {
    if (reminderMayNeedRestore) {
      await _restoreReminder(
        context,
        exam,
        previousReminderDays!,
        reminders,
      );
    }
    _showMessage(context, 'Notifications are unavailable on this device.');
  } on UnsupportedError catch (error) {
    if (reminderMayNeedRestore) {
      await _restoreReminder(
        context,
        exam,
        previousReminderDays!,
        reminders,
      );
    }
    _showMessage(context, error.message.toString());
  } on StateError catch (error) {
    if (reminderMayNeedRestore) {
      await _restoreReminder(
        context,
        exam,
        previousReminderDays!,
        reminders,
      );
    }
    _showMessage(context, error.message.toString());
  }
}

Future<void> _restoreReminder(
  BuildContext context,
  Exam exam,
  int daysBefore,
  DeadlineReminderService reminders,
) async {
  try {
    final restored = await reminders.setReminder(exam, daysBefore);
    if (!restored) {
      _showMessage(
        context,
        'The exam remains saved, but its reminder could not be restored.',
      );
    }
  } on PlatformException catch (error) {
    _showMessage(
      context,
      'The exam remains saved, but its reminder could not be restored: ${error.message ?? "Notification error."}',
    );
  } on MissingPluginException {
    _showMessage(
      context,
      'The exam remains saved, but notifications are unavailable on this device.',
    );
  } on UnsupportedError catch (error) {
    _showMessage(
      context,
      'The exam remains saved, but its reminder could not be restored: ${error.message}',
    );
  } on StateError catch (error) {
    _showMessage(
      context,
      'The exam remains saved, but its reminder could not be restored: ${error.message}',
    );
  }
}

void _showMessage(BuildContext context, String message) {
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
