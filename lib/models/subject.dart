class Subject {
  final String name;
  final int id;
  final int teacherId;

  Subject({required this.name, required this.id, required this.teacherId});

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      name: json['name'],
      id: json['id'],
      teacherId: json['teacher_id'],
    );
  }
}

class SubjectCreate {
  final String name;

  SubjectCreate({required this.name});

  Map<String, dynamic> toJson() {
    return {
      'name': name,
    };
  }
}
