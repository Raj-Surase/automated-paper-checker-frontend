class DashboardStats {
  final int totalTests;
  final int totalSubjects;
  final int totalStudents;
  final double averageScore;
  final List<dynamic> recentTests;
  final List<dynamic> recentStudents;

  DashboardStats({
    required this.totalTests,
    required this.totalSubjects,
    required this.totalStudents,
    required this.averageScore,
    required this.recentTests,
    required this.recentStudents,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalTests: json['total_tests'],
      totalSubjects: json['total_subjects'],
      totalStudents: json['total_students'],
      averageScore: (json['average_score'] as num).toDouble(),
      recentTests: json['recent_tests'] ?? [],
      recentStudents: json['recent_students'] ?? [],
    );
  }
}
