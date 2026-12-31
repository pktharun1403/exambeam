import 'package:material_ui/material_ui.dart';

import '../models/exam.dart';
import '../widgets/exam_card.dart';
import 'exam_details_screen.dart';

class ExamListScreen extends StatefulWidget {
  const ExamListScreen({
    super.key,
    this.exams = sampleGovernmentExams,
  });

  final List<Exam> exams;

  @override
  State<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends State<ExamListScreen> {
  static const _categories = ['All', 'UPSC', 'SSC', 'Banking', 'Railway', 'State Government'];

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _searchQuery.trim().toLowerCase();
    final filteredExams = widget.exams.where((exam) {
      final matchesName = exam.examName.toLowerCase().contains(query);
      final matchesCategory = _selectedCategory == 'All' || exam.category == _selectedCategory;
      return matchesName && matchesCategory;
    }).toList();
    final countLabel = '${filteredExams.length} ${filteredExams.length == 1 ? 'exam' : 'exams'}';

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
            _selectedCategory == 'All'
                ? '$countLabel available across all categories.'
                : '$countLabel in $_selectedCategory.',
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
                      widget.exams.isEmpty
                          ? 'No exams yet'
                          : query.isEmpty && _selectedCategory != 'All'
                              ? 'No exams in $_selectedCategory'
                              : 'No matching exams',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.exams.isEmpty
                          ? 'Your scheduled exams will appear here.'
                          : query.isEmpty && _selectedCategory != 'All'
                              ? 'There are no sample exams in this category yet.'
                              : 'Try another exam name or category.',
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
                child: ExamCard(
                  exam: exam,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ExamDetailsScreen(exam: exam),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
