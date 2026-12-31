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
    category: 'Railway (RRB)',
    department: 'Railway Recruitment Board (RRB)',
  ),
];
