import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exam.dart';
import '../services/deadline_reminder_service.dart';
import '../services/saved_exams_store.dart';
import '../widgets/exam_card.dart';
import 'exam_details_screen.dart';

enum _ExamStatusFilter {
  all('All statuses'),
  openApplications('Open applications'),
  upcomingExams('Upcoming exams'),
  closedApplications('Closed applications');

  const _ExamStatusFilter(this.label);

  final String label;
}

class ExamListScreen extends StatefulWidget {
  const ExamListScreen({
    super.key,
    required this.favorites,
    required this.reminders,
    this.exams = sampleGovernmentExams,
  });

  final SavedExamsStore favorites;
  final DeadlineReminderService reminders;
  final List<Exam> exams;

  @override
  State<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends State<ExamListScreen> {
  static const _categories = ['All', 'UPSC', 'SSC', 'Banking', 'Railway', 'State Government'];

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  _ExamStatusFilter _selectedStatus = _ExamStatusFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _searchQuery.trim().toLowerCase();
    final today = DateUtils.dateOnly(DateTime.now());
    final filteredExams = widget.exams.where((exam) {
      final matchesName = exam.examName.toLowerCase().contains(query);
      final matchesCategory = _selectedCategory == 'All' || exam.category == _selectedCategory;
      return matchesName && matchesCategory && _matchesStatus(exam, today);
    }).toList();
    final countLabel = '${filteredExams.length} ${filteredExams.length == 1 ? 'exam' : 'exams'}';
    final summary = _selectedStatus != _ExamStatusFilter.all
        ? '$countLabel matching ${_selectedStatus.label.toLowerCase()}.'
        : _selectedCategory == 'All'
            ? '$countLabel available across all categories.'
            : '$countLabel in $_selectedCategory.';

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
            summary,
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search exams by name',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerLow,
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories
                .map(
                  (category) => ChoiceChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (_) => setState(() => _selectedCategory = category),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Text('Filter by status', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _ExamStatusFilter.values
                .map(
                  (status) => ChoiceChip(
                    label: Text(status.label),
                    selected: _selectedStatus == status,
                    onSelected: (_) => setState(() => _selectedStatus = status),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          if (filteredExams.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      widget.exams.isEmpty ? Icons.event_note_outlined : Icons.search_off_rounded,
                      color: theme.colorScheme.primary,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _emptyStateTitle(query),
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _emptyStateMessage(query),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          else
            ...filteredExams.map(
              (exam) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AnimatedBuilder(
                  animation: widget.favorites,
                  builder: (context, _) => ExamCard(
                    exam: exam,
                    isSaved: widget.favorites.isSaved(exam),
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
            ),
        ],
      ),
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

  bool _matchesStatus(Exam exam, DateTime today) {
    switch (_selectedStatus) {
      case _ExamStatusFilter.all:
        return true;
      case _ExamStatusFilter.openApplications:
        final start = exam.applicationStartDate;
        final closing = exam.applicationClosingDate;
        return start != null &&
            closing != null &&
            !DateUtils.dateOnly(start).isAfter(today) &&
            !DateUtils.dateOnly(closing).isBefore(today);
      case _ExamStatusFilter.upcomingExams:
        final examDate = exam.examDate;
        return examDate != null && !DateUtils.dateOnly(examDate).isBefore(today);
      case _ExamStatusFilter.closedApplications:
        final closing = exam.applicationClosingDate;
        return closing != null && DateUtils.dateOnly(closing).isBefore(today);
    }
  }

  String _emptyStateTitle(String query) {
    if (widget.exams.isEmpty) {
      return 'No exams yet';
    }
    if (query.isEmpty && _selectedStatus != _ExamStatusFilter.all) {
      return 'No exams match ${_selectedStatus.label}';
    }
    if (query.isEmpty && _selectedCategory != 'All') {
      return 'No exams in $_selectedCategory';
    }
    return 'No matching exams';
  }

  String _emptyStateMessage(String query) {
    if (widget.exams.isEmpty) {
      return 'Your scheduled exams will appear here.';
    }
    if (query.isEmpty && _selectedStatus != _ExamStatusFilter.all) {
      return 'Add exam dates to see exams in this status.';
    }
    if (query.isEmpty && _selectedCategory != 'All') {
      return 'There are no sample exams in this category yet.';
    }
    return 'Try another exam name or filter.';
  }
}
