class TestResult {
  final int testId;
  final int studentId;
  final double score;
  final List<dynamic> studentAnswers;
  final String? answerSheetUrl;
  final int id;

  TestResult({
    required this.testId,
    required this.studentId,
    required this.score,
    required this.studentAnswers,
    this.answerSheetUrl,
    required this.id,
  });

  factory TestResult.fromJson(Map<String, dynamic> json) {
    return TestResult(
      testId: json['test_id'],
      studentId: json['student_id'],
      score: (json['score'] as num).toDouble(),
      studentAnswers: json['student_answers'] ?? [],
      answerSheetUrl: json['answer_sheet_url'],
      id: json['id'],
    );
  }
}
