class Exam {
  const Exam({
    required this.title,
    required this.category,
    this.date,
  });

  final String title;
  final String category;
  final DateTime? date;
}

const sampleGovernmentExams = <Exam>[
  Exam(title: 'Civil Services Examination', category: 'UPSC'),
  Exam(title: 'Combined Graduate Level (CGL)', category: 'SSC'),
  Exam(title: 'IBPS Probationary Officer (PO)', category: 'Banking'),
  Exam(title: 'Non-Technical Popular Categories (NTPC)', category: 'Railway (RRB)'),
];
