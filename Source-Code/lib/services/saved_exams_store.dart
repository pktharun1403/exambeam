import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/exam.dart';

class SavedExamsStore extends ChangeNotifier {
  static const _preferenceKey = 'saved_government_exam_names';

  final Set<String> _savedExamNames = {};
  SharedPreferences? _preferences;
  bool _disposed = false;

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    if (_disposed) {
      return;
    }

    _preferences = preferences;
    _savedExamNames
      ..clear()
      ..addAll(preferences.getStringList(_preferenceKey) ?? const []);
    notifyListeners();
  }

  bool isSaved(Exam exam) => _savedExamNames.contains(exam.examName);

  List<Exam> savedExamsFrom(Iterable<Exam> exams) =>
      exams.where(isSaved).toList();

  Future<bool> toggle(Exam exam) async {
    final updatedNames = Set<String>.from(_savedExamNames);
    if (!updatedNames.add(exam.examName)) {
      updatedNames.remove(exam.examName);
    }

    final preferences = _preferences;
    if (preferences != null) {
      final saved = await preferences.setStringList(
        _preferenceKey,
        updatedNames.toList()..sort(),
      );
      if (!saved) {
        return false;
      }
    }

    if (_disposed) {
      return false;
    }

    _savedExamNames
      ..clear()
      ..addAll(updatedNames);
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
