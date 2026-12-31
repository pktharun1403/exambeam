import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../models/exam.dart';

const reminderLeadDays = [7, 3, 1];

DateTime getDeadlineReminderTime(DateTime deadline, int daysBefore) =>
    DateTime(deadline.year, deadline.month, deadline.day - daysBefore, 9);

class DeadlineReminderService extends ChangeNotifier {
  DeadlineReminderService({
    FlutterLocalNotificationsPlugin? notifications,
  }) : _notifications = notifications ?? FlutterLocalNotificationsPlugin();

  static const _preferencePrefix = 'deadline_reminder_days_';
  static const _channelId = 'application_deadline_reminders';

  final FlutterLocalNotificationsPlugin _notifications;
  final Map<String, int> _selectedDays = {};
  SharedPreferences? _preferences;
  bool _notificationsInitialized = false;
  bool _disposed = false;

  bool get supportsScheduledReminders =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> load(
    Iterable<Exam> exams, {
    required bool Function(Exam) isSaved,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    if (_disposed) {
      return;
    }

    _preferences = preferences;
    _selectedDays.clear();
    final examsToSchedule = <Exam>[];
    final examsToCancel = <Exam>[];
    for (final exam in exams) {
      final days = preferences.getInt(_preferenceKey(exam));
      if (!reminderLeadDays.contains(days)) {
        continue;
      }

      final deadline = exam.applicationClosingDate;
      if (!isSaved(exam) ||
          deadline == null ||
          !getDeadlineReminderTime(deadline, days!).isAfter(DateTime.now())) {
        examsToCancel.add(exam);
        continue;
      }
      _selectedDays[exam.examName] = days;
      examsToSchedule.add(exam);
    }

    if (supportsScheduledReminders &&
        (examsToSchedule.isNotEmpty || examsToCancel.isNotEmpty)) {
      await _ensureNotificationsInitialized();
      for (final exam in examsToCancel) {
        await _notifications.cancel(id: _notificationId(exam));
      }
      for (final exam in examsToSchedule) {
        await _schedule(exam, _selectedDays[exam.examName]!);
      }
    }
    for (final exam in examsToCancel) {
      final removed = await preferences.remove(_preferenceKey(exam));
      if (!removed && preferences.containsKey(_preferenceKey(exam))) {
        throw StateError('Could not remove an inactive deadline reminder.');
      }
    }
    if (_disposed) {
      return;
    }
    notifyListeners();
  }

  int? daysBefore(Exam exam) => _selectedDays[exam.examName];

  Future<bool> setReminder(Exam exam, int? daysBefore) async {
    if (daysBefore != null && !supportsScheduledReminders) {
      throw UnsupportedError('Scheduled reminders are only available on Android.');
    }

    final preferences = _preferences;
    if (preferences == null) {
      throw StateError('Reminder preferences have not been loaded.');
    }
    if (daysBefore != null && !reminderLeadDays.contains(daysBefore)) {
      throw ArgumentError.value(daysBefore, 'daysBefore', 'Choose 7, 3, or 1 day.');
    }

    final previousDays = _selectedDays[exam.examName];
    final notificationId = _notificationId(exam);
    final preferenceKey = _preferenceKey(exam);

    if (daysBefore == null) {
      if (supportsScheduledReminders) {
        await _ensureNotificationsInitialized();
        await _notifications.cancel(id: notificationId);
      }
      final removed = await preferences.remove(preferenceKey);
      if (!removed && preferences.containsKey(preferenceKey)) {
        if (previousDays != null) {
          await _schedule(exam, previousDays);
        }
        throw StateError('Could not remove the saved reminder preference.');
      }
      _selectedDays.remove(exam.examName);
      _notifyListeners();
      return true;
    }

    final deadline = exam.applicationClosingDate;
    if (deadline == null) {
      throw StateError('A closing date is needed before setting a reminder.');
    }
    final reminderTime = getDeadlineReminderTime(deadline, daysBefore);
    if (!reminderTime.isAfter(DateTime.now())) {
      throw StateError('The selected reminder time has already passed.');
    }

    await _ensureNotificationsInitialized();
    final androidNotifications = _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final notificationsEnabled = await androidNotifications?.areNotificationsEnabled();
    if (notificationsEnabled != true) {
      final permissionGranted =
          await androidNotifications?.requestNotificationsPermission();
      final notificationsEnabledAfterRequest =
          await androidNotifications?.areNotificationsEnabled();
      if (permissionGranted != true ||
          notificationsEnabledAfterRequest != true) {
        return false;
      }
    }

    if (!reminderTime.isAfter(DateTime.now())) {
      throw StateError('The selected reminder time has already passed.');
    }

    final saved = await preferences.setInt(preferenceKey, daysBefore);
    if (!saved) {
      throw StateError('Could not save the reminder preference.');
    }
    try {
      await _schedule(exam, daysBefore);
    } on PlatformException {
      await _restorePreference(preferences, preferenceKey, previousDays);
      rethrow;
    } on MissingPluginException {
      await _restorePreference(preferences, preferenceKey, previousDays);
      rethrow;
    } on UnsupportedError {
      await _restorePreference(preferences, preferenceKey, previousDays);
      rethrow;
    } on StateError {
      await _restorePreference(preferences, preferenceKey, previousDays);
      rethrow;
    }

    _selectedDays[exam.examName] = daysBefore;
    _notifyListeners();
    return true;
  }

  Future<void> _ensureNotificationsInitialized() async {
    if (_notificationsInitialized) {
      return;
    }

    timezone_data.initializeTimeZones();
    final initialized = await _notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    if (initialized == false) {
      throw StateError('Could not initialize deadline notifications.');
    }
    _notificationsInitialized = true;
  }

  Future<void> _schedule(Exam exam, int daysBefore) {
    final deadline = exam.applicationClosingDate!;
    final reminderTime = getDeadlineReminderTime(deadline, daysBefore);
    return _notifications.zonedSchedule(
      id: _notificationId(exam),
      title: 'Application deadline reminder',
      body: '${exam.examName} closes in $daysBefore ${daysBefore == 1 ? 'day' : 'days'}.',
      scheduledDate: timezone.TZDateTime.from(
        reminderTime,
        timezone.getLocation('UTC'),
      ),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Application deadlines',
          channelDescription: 'Reminders before government exam application deadlines.',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  String _preferenceKey(Exam exam) =>
      '$_preferencePrefix${Uri.encodeComponent(exam.examName)}';

  Future<void> _restorePreference(
    SharedPreferences preferences,
    String preferenceKey,
    int? previousDays,
  ) async {
    if (previousDays == null) {
      await preferences.remove(preferenceKey);
      if (preferences.containsKey(preferenceKey)) {
        throw StateError('Could not restore the previous reminder preference.');
      }
    } else {
      final restored = await preferences.setInt(preferenceKey, previousDays);
      if (!restored) {
        throw StateError('Could not restore the previous reminder preference.');
      }
    }
  }

  int _notificationId(Exam exam) {
    var hash = 0x811c9dc5;
    for (final codeUnit in exam.examName.codeUnits) {
      hash = ((hash ^ codeUnit) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  void _notifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
