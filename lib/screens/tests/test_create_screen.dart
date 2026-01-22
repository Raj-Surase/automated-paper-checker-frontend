import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/student.dart';
import '../../models/subject.dart';
import '../../models/test.dart'; // For Question and TestCreate
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';

class TestCreateScreen extends StatefulWidget {
  const TestCreateScreen({super.key});

  @override
  State<TestCreateScreen> createState() => _TestCreateScreenState();
}

class _TestCreateScreenState extends State<TestCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _maxMarksController = TextEditingController();
  
  Subject? _selectedSubject;
  List<Subject> _subjects = [];
  
  List<Student> _allStudents = [];
  final List<int> _selectedStudentIds = []; // Stores IDs

  List<Question> _parsedQuestions = [];
  bool _isUploading = false;
  bool _isCreating = false;

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final token = Provider.of<AuthProvider>(context, listen: false).token!;
    try {
      final subjects = await _apiService.getSubjects(token);
      final students = await _apiService.getStudents(token);
      setState(() {
        _subjects = subjects;
        _allStudents = students;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading data: $e')));
    }
  }

  Future<void> _pickAndParsePdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _isUploading = true;
      });
      
      try {
        final token = Provider.of<AuthProvider>(context, listen: false).token!;
        final file = File(result.files.single.path!);
        final response = await _apiService.uploadPdfAndParse(token, file);
        
        List<dynamic> qList = [];
           if (response is List) {
          qList = response;
        } else if (response is Map) {
          if (response.containsKey('extracted_data')) {
            qList = response['extracted_data'];
          } else if (response.containsKey('questions')) {
            qList = response['questions'];
          }
        }

        if (qList.isNotEmpty) {
           setState(() {
            _parsedQuestions = qList.map((q) => Question.fromJson(q)).toList();
            _updateMaxMarks();
          });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Parsed ${_parsedQuestions.length} questions')));
        } else {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No questions found in response')));
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error parsing PDF: $e')));
      } finally {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  void _updateMaxMarks() {
    double total = 0;
    for (var q in _parsedQuestions) {
      total += q.marks;
    }
    _maxMarksController.text = total.toString();
  }

  Future<void> _editQuestion(int index) async {
    final q = _parsedQuestions[index];
    final qController = TextEditingController(text: q.question);
    final aController = TextEditingController(text: q.answer);
    final mController = TextEditingController(text: q.marks.toString());

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Question'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: qController,
                decoration: const InputDecoration(labelText: 'Question'),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: aController,
                decoration: const InputDecoration(labelText: 'Answer'),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: mController,
                decoration: const InputDecoration(labelText: 'Marks'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                _parsedQuestions[index] = Question(
                  question: qController.text,
                  answer: aController.text,
                  marks: double.tryParse(mController.text) ?? 0,
                );
                _updateMaxMarks();
              });
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _createTest() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a subject')));
      return;
    }
    if (_selectedStudentIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select at least one student')));
      return;
    }
    if (_parsedQuestions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please upload and parse a question paper')));
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token!;
      final testCreate = TestCreate(
        title: _titleController.text,
        maxMarks: double.parse(_maxMarksController.text),
        subjectId: _selectedSubject!.id,
        questionPaper: _parsedQuestions,
        studentIds: _selectedStudentIds,
      );

      await _apiService.createTest(token, testCreate);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Test created successfully')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error creating test: $e')));
    } finally {
       setState(() {
        _isCreating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Test')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Test Title', prefixIcon: Icon(Icons.title)),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _maxMarksController,
                decoration: const InputDecoration(labelText: 'Max Marks (Auto-calculated)', prefixIcon: Icon(Icons.grade)),
                keyboardType: TextInputType.number,
                readOnly: true,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Subject>(
                value: _selectedSubject,
                decoration: const InputDecoration(labelText: 'Subject', prefixIcon: Icon(Icons.book)),
                items: _subjects.map((s) => DropdownMenuItem(value: s, child: Text(s.name))).toList(),
                onChanged: (val) => setState(() => _selectedSubject = val),
              ),
              const SizedBox(height: 24),
              const Text('Assign Students', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _allStudents.isEmpty 
                  ? const Center(child: Text("No students available"))
                  : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _allStudents.length,
                  itemBuilder: (context, index) {
                    final student = _allStudents[index];
                    final isSelected = _selectedStudentIds.contains(student.id);
                    return CheckboxListTile(
                      title: Text(student.name),
                      subtitle: Text(student.rollNo),
                      value: isSelected,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _selectedStudentIds.add(student.id);
                          } else {
                            _selectedStudentIds.remove(student.id);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isUploading ? null : _pickAndParsePdf,
                  icon: _isUploading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.upload_file),
                  label: Text(_isUploading ? 'Uploading & Parsing...' : 'Upload Question Paper (PDF)'),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                ),
              ),
              if (_parsedQuestions.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Parsed ${_parsedQuestions.length} questions (Tap to edit):', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade50,
                  ),
                  child: ListView.separated(
                    itemCount: _parsedQuestions.length,
                    separatorBuilder: (ctx, i) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final q = _parsedQuestions[index];
                      return ListTile(
                        leading: CircleAvatar(child: Text('${index + 1}', style: const TextStyle(fontSize: 12))),
                        title: Text(q.question, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
                        subtitle: Text('Ans: ${q.answer}\nMarks: ${q.marks}', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                        isThreeLine: true,
                        trailing: const Icon(Icons.edit, size: 20, color: Colors.blue),
                        onTap: () => _editQuestion(index),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isCreating ? null : _createTest,
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: Text(_isCreating ? 'Creating Test...' : 'Create Test', style: const TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
