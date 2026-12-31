class Exam {
  const Exam({
    required this.examName,
    required this.category,
    required this.department,
    this.applicationStartDate,
    this.applicationClosingDate,
    this.examDate,
    this.vacancies,
    this.eligibility,
  });

  final String examName;
  final String category;
  final String department;
  final DateTime? applicationStartDate;
  final DateTime? applicationClosingDate;
  final DateTime? examDate;
  final int? vacancies;
  final String? eligibility;
}

bool isApplicationOpen(Exam exam, DateTime asOf) {
  final startDate = exam.applicationStartDate;
  final closingDate = exam.applicationClosingDate;
  if (startDate == null || closingDate == null) {
    return false;
  }

  final today = DateTime(asOf.year, asOf.month, asOf.day);
  final start = DateTime(startDate.year, startDate.month, startDate.day);
  final closing = DateTime(closingDate.year, closingDate.month, closingDate.day);
  return !start.isAfter(today) && !closing.isBefore(today);
}

class ExamDeadline {
  const ExamDeadline({
    required this.exam,
    required this.closingDate,
  });

  final Exam exam;
  final DateTime closingDate;

  int daysRemainingFrom(DateTime asOf) {
    final today = DateTime.utc(asOf.year, asOf.month, asOf.day);
    final deadline = DateTime.utc(closingDate.year, closingDate.month, closingDate.day);
    return deadline.difference(today).inDays;
  }
}

List<ExamDeadline> getUpcomingApplicationDeadlines(Iterable<Exam> exams, DateTime asOf) {
  final today = DateTime(asOf.year, asOf.month, asOf.day);
  final deadlines = <ExamDeadline>[];

  for (final exam in exams) {
    final closingDate = exam.applicationClosingDate;
    if (closingDate == null) {
      continue;
    }

    final date = DateTime(closingDate.year, closingDate.month, closingDate.day);
    if (!date.isBefore(today)) {
      deadlines.add(ExamDeadline(exam: exam, closingDate: date));
    }
  }

  deadlines.sort((a, b) => a.closingDate.compareTo(b.closingDate));
  return deadlines;
}

const sampleGovernmentExams = <Exam>[
  Exam(
    examName: 'Civil Services Examination',
    category: 'UPSC',
    department: 'Union Public Service Commission (UPSC)',
  ),
  Exam(
    examName: 'Combined Graduate Level (CGL)',
    category: 'SSC',
    department: 'Staff Selection Commission (SSC)',
  ),
  Exam(
    examName: 'IBPS Probationary Officer (PO)',
    category: 'Banking',
    department: 'Institute of Banking Personnel Selection (IBPS)',
  ),
  Exam(
    examName: 'Non-Technical Popular Categories (NTPC)',
    category: 'Railway',
    department: 'Railway Recruitment Board (RRB)',
  ),
];
