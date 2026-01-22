import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../models/auth_models.dart';
import '../models/dashboard_models.dart';
import '../models/student.dart';
import '../models/subject.dart';
import '../models/test.dart';
import '../models/test_result.dart';

class ApiService {
  // Use 10.224.245.249 for Android Emulator, localhost for iOS/Web
  static String get baseUrl {
    if (kIsWeb) return 'https://automated-paper-checker-backend.onrender.com';
    if (Platform.isAndroid)
      return 'https://automated-paper-checker-backend.onrender.com';
    return 'https://automated-paper-checker-backend.onrender.com';
  }

  Future<Map<String, String>> _getHeaders(
    String token, {
    bool isJson = true,
  }) async {
    final headers = {'Authorization': 'Bearer $token'};
    if (isJson) {
      headers['Content-Type'] = 'application/json';
    }
    return headers;
  }

  Future<Token> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/token'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'username': username, 'password': password},
    );

    if (response.statusCode == 200) {
      return Token.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }

  Future<User> register(UserCreate user) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to register: ${response.body}');
    }
  }

  // Dashboard
  Future<DashboardStats> getDashboardStats(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard/'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode == 200) {
      return DashboardStats.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load dashboard stats: ${response.body}');
    }
  }

  // Subjects
  Future<List<Subject>> getSubjects(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/subjects/'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Subject.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load subjects: ${response.body}');
    }
  }

  Future<Subject> createSubject(String token, SubjectCreate subject) async {
    final response = await http.post(
      Uri.parse('$baseUrl/subjects/'),
      headers: await _getHeaders(token),
      body: jsonEncode(subject.toJson()),
    );

    if (response.statusCode == 200) {
      return Subject.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create subject: ${response.body}');
    }
  }

  Future<Subject> updateSubject(
    String token,
    int id,
    SubjectCreate subject,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/subjects/$id'),
      headers: await _getHeaders(token),
      body: jsonEncode(subject.toJson()),
    );

    if (response.statusCode == 200) {
      return Subject.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update subject: ${response.body}');
    }
  }

  Future<void> deleteSubject(String token, int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/subjects/$id'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete subject: ${response.body}');
    }
  }

  // Students
  Future<List<Student>> getStudents(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/students/'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Student.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load students: ${response.body}');
    }
  }

  Future<Student> createStudent(String token, StudentCreate student) async {
    final response = await http.post(
      Uri.parse('$baseUrl/students/'),
      headers: await _getHeaders(token),
      body: jsonEncode(student.toJson()),
    );

    if (response.statusCode == 200) {
      return Student.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create student: ${response.body}');
    }
  }

  Future<Student> updateStudent(
    String token,
    int id,
    StudentCreate student,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/students/$id'),
      headers: await _getHeaders(token),
      body: jsonEncode(student.toJson()),
    );

    if (response.statusCode == 200) {
      return Student.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update student: ${response.body}');
    }
  }

  Future<void> deleteStudent(String token, int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/students/$id'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete student: ${response.body}');
    }
  }

  // Tests
  Future<List<Test>> getTests(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tests/'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Test.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load tests: ${response.body}');
    }
  }

  Future<Test> createTest(String token, TestCreate test) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tests/'),
      headers: await _getHeaders(token),
      body: jsonEncode(test.toJson()),
    );

    if (response.statusCode == 200) {
      return Test.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create test: ${response.body}');
    }
  }

  Future<Test> updateTest(String token, int id, TestCreate test) async {
    final response = await http.put(
      Uri.parse('$baseUrl/tests/$id'),
      headers: await _getHeaders(token),
      body: jsonEncode(test.toJson()),
    );

    if (response.statusCode == 200) {
      return Test.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update test: ${response.body}');
    }
  }

  Future<void> deleteTest(String token, int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/tests/$id'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete test: ${response.body}');
    }
  }

  // Upload PDF
  Future<dynamic> uploadPdfAndParse(String token, File file) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/tests/upload-pdf/'),
    );
    request.headers.addAll({'Authorization': 'Bearer $token'});

    final mimeTypeData = lookupMimeType(file.path)?.split('/');
    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        file.path,
        contentType: mimeTypeData != null
            ? MediaType(mimeTypeData[0], mimeTypeData[1])
            : null,
      ),
    );

    final response = await request.send();
    final responseStr = await response.stream.bytesToString();

    print("Upload answer sheet response: ${responseStr}");

    if (response.statusCode == 200) {
      return jsonDecode(responseStr);
    } else {
      throw Exception('Failed to parse PDF: $responseStr');
    }
  }

  // Profile
  Future<User> getProfile(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/profile/'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load profile: ${response.body}');
    }
  }

  Future<User> updateProfile(String token, UserBase user) async {
    final response = await http.put(
      Uri.parse('$baseUrl/profile/'),
      headers: await _getHeaders(token),
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update profile: ${response.body}');
    }
  }

  // Upload Answer Sheet
  Future<void> uploadAnswerSheet(
    String token,
    int testId,
    int studentId,
    File file,
  ) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse(
        '$baseUrl/tests/$testId/students/$studentId/upload-answer-sheet/',
      ),
    );
    request.headers.addAll({'Authorization': 'Bearer $token'});

    final mimeTypeData = lookupMimeType(file.path)?.split('/');
    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        file.path,
        contentType: mimeTypeData != null
            ? MediaType(mimeTypeData[0], mimeTypeData[1])
            : null,
      ),
    );

    final response = await request.send();
    final responseStr = await response.stream.bytesToString();

    if (response.statusCode != 200) {
      throw Exception('Failed to upload answer sheet: $responseStr');
    }
  }

  // Test Results
  Future<List<TestResult>> getTestResults(String token, int testId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tests/$testId/results/'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => TestResult.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load test results: ${response.body}');
    }
  }

  Future<TestResult> updateResult(
    String token,
    int resultId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/results/$resultId'),
      headers: await _getHeaders(token),
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return TestResult.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update result: ${response.body}');
    }
  }
}
