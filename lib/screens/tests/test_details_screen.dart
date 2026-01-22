import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/student.dart';
import '../../models/test.dart';
import '../../models/test_result.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';

class TestDetailsScreen extends StatefulWidget {
  final Test test;
  const TestDetailsScreen({super.key, required this.test});

  @override
  State<TestDetailsScreen> createState() => _TestDetailsScreenState();
}

class _TestDetailsScreenState extends State<TestDetailsScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<TestResult>> _resultsFuture;
  List<Student> _students = [];

  @override
  void initState() {
    super.initState();
    _loadData();
    _refreshResults();
  }

  void _loadData() async {
    final token = Provider.of<AuthProvider>(context, listen: false).token!;
    try {
      final students = await _apiService.getStudents(token);
      if (mounted) {
        setState(() {
          _students = students;
        });
      }
    } catch (e) {
      // Ignore
    }
  }

  void _refreshResults() {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token != null) {
      setState(() {
        _resultsFuture = _apiService.getTestResults(token, widget.test.id);
      });
    }
  }

  Student? _getStudentById(int id) {
    try {
      return _students.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> _showUploadDialog() async {
    Student? selectedStudent;
    File? selectedFile;
    bool isUploading = false;
    
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Upload Answer Sheet'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Student>(
                    value: selectedStudent,
                    hint: const Text('Select Student'),
                    items: _students.map((s) => DropdownMenuItem(value: s, child: Text('${s.name} (${s.rollNo})'))).toList(),
                    onChanged: (val) => setState(() => selectedStudent = val),
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () async {
                        final result = await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: ['pdf', 'jpg', 'png'],
                        );
                        if (result != null) {
                          setState(() => selectedFile = File(result.files.single.path!));
                        }
                      },
                      child: Text(selectedFile == null ? 'Pick File (PDF/Image)' : 'File: ${selectedFile!.path.split('/').last}'),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                FilledButton(
                  onPressed: isUploading ? null : () async {
                    if (selectedStudent == null || selectedFile == null) return;
                    setState(() => isUploading = true);
                    try {
                      final token = Provider.of<AuthProvider>(context, listen: false).token!;
                      await _apiService.uploadAnswerSheet(token, widget.test.id, selectedStudent!.id, selectedFile!);
                      if (context.mounted) Navigator.pop(context);
                      _refreshResults();
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                        setState(() => isUploading = false);
                      }
                    }
                  },
                  child: isUploading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Upload'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _editResult(TestResult result) async {
    final scoreController = TextEditingController(text: result.score.toString());
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Result'),
        content: TextField(
          controller: scoreController,
          decoration: const InputDecoration(labelText: 'Score', border: OutlineInputBorder()),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              try {
                final token = Provider.of<AuthProvider>(context, listen: false).token!;
                await _apiService.updateResult(token, result.id, {
                  // We need to pass other fields too as per standard PUT, but let's see if partial works or if we need to reconstruct.
                  // The API doc implies we send the whole object.
                  // Let's send the critical fields.
                  'test_id': result.testId,
                  'student_id': result.studentId,
                  'score': double.parse(scoreController.text),
                  'student_answers': result.studentAnswers,
                  'answer_sheet_url': result.answerSheetUrl,
                });
                if (mounted) Navigator.pop(context);
                _refreshResults();
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.test.title, style: const TextStyle(fontWeight: FontWeight.bold))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showUploadDialog,
        label: const Text('Upload Answer Sheet'),
        icon: const Icon(Icons.upload),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              color: Colors.blue.shade50,
              child: ListTile(
                leading: const Icon(Icons.info, color: Colors.blue),
                title: Text('Max Marks: ${widget.test.maxMarks}'),
                subtitle: Text('Questions: ${widget.test.questionPaper.length}'),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<TestResult>>(
              future: _resultsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                   return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.assessment_outlined, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text('No results yet', style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  );
                }

                final results = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final result = results[index];
                    final student = _getStudentById(result.studentId);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.purple.shade100,
                          child: Text(student?.name.isNotEmpty == true ? student!.name[0] : 'S', style: TextStyle(color: Colors.purple.shade800)),
                        ),
                        title: Text(student?.name ?? 'Student #${result.studentId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Score: ${result.score} / ${widget.test.maxMarks}'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () => _editResult(result),
                                      icon: const Icon(Icons.edit, size: 16),
                                      label: const Text('Edit Score'),
                                    ),
                                  ],
                                ),
                                if (result.answerSheetUrl != null)
                                   ListTile(
                                     leading: const Icon(Icons.attachment),
                                     title: const Text('Answer Sheet Available'),
                                     trailing: const Icon(Icons.download),
                                     onTap: () {
                                       // Implement download if url is valid
                                     },
                                   ),
                                const Divider(),
                                ...result.studentAnswers.map<Widget>((ans) {
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text('Q: ${ans['question'] ?? ''}', style: const TextStyle(fontSize: 14)),
                                    subtitle: RichText(
                                      text: TextSpan(
                                        style: DefaultTextStyle.of(context).style,
                                        children: [
                                          const TextSpan(text: 'Ans: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                          TextSpan(text: '${ans['student_answer'] ?? 'No Answer'}\n', style: TextStyle(color: Colors.grey[800], fontSize: 13)),
                                          const TextSpan(text: 'Marks: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13)),
                                          TextSpan(text: '${ans['marks_awarded'] ?? 0}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
