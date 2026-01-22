class Student {
  final String rollNo;
  final String name;
  final String mobile;
  final int id;

  Student({required this.rollNo, required this.name, required this.mobile, required this.id});

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      rollNo: json['roll_no'],
      name: json['name'],
      mobile: json['mobile'],
      id: json['id'],
    );
  }
}

class StudentCreate {
  final String rollNo;
  final String name;
  final String mobile;

  StudentCreate({required this.rollNo, required this.name, required this.mobile});

  Map<String, dynamic> toJson() {
    return {
      'roll_no': rollNo,
      'name': name,
      'mobile': mobile,
    };
  }
}
