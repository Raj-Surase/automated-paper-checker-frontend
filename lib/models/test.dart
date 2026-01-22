class Question {
  final String question;
  final String answer;
  final double marks;

  Question({required this.question, required this.answer, required this.marks});

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      question: json['question'],
      answer: json['answer'],
      marks: (json['marks'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'answer': answer,
      'marks': marks,
    };
  }
}

class Test {
  final String title;
  final double maxMarks;
  final int subjectId;
  final List<Question> questionPaper;
  final int id;

  Test({
    required this.title,
    required this.maxMarks,
    required this.subjectId,
    required this.questionPaper,
    required this.id,
  });

  factory Test.fromJson(Map<String, dynamic> json) {
    return Test(
      title: json['title'],
      maxMarks: (json['max_marks'] as num).toDouble(),
      subjectId: json['subject_id'],
      questionPaper: (json['question_paper'] as List)
          .map((e) => Question.fromJson(e))
          .toList(),
      id: json['id'],
    );
  }
}

class TestCreate {
  final String title;
  final double maxMarks;
  final int subjectId;
  final List<Question> questionPaper;
  final List<int> studentIds;

  TestCreate({
    required this.title,
    required this.maxMarks,
    required this.subjectId,
    required this.questionPaper,
    required this.studentIds,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'max_marks': maxMarks,
      'subject_id': subjectId,
      'question_paper': questionPaper.map((e) => e.toJson()).toList(),
      'student_ids': studentIds,
    };
  }
}
