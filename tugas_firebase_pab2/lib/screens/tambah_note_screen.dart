import 'package:flutter/material.dart';
import 'package:tugas_firebase_pab2/models/course.dart';
import 'package:tugas_firebase_pab2/models/note.dart';
import 'package:tugas_firebase_pab2/services/firebase_service.dart';

class TambahNoteScreen extends StatefulWidget {
  // Parameter ini dibuat opsional (boleh kosong)
  final Course? initialCourse;

  const TambahNoteScreen({super.key, this.initialCourse});

  @override
  State<TambahNoteScreen> createState() => _TambahNoteScreenState();
}

class _TambahNoteScreenState extends State<TambahNoteScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();
  
  String? _selectedCourseId;
  String? _selectedCourseName;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Jika diakses dari detail mata kuliah, dropdown otomatis terisi
    if (widget.initialCourse != null) {
      _selectedCourseId = widget.initialCourse!.id;
      _selectedCourseName = widget.initialCourse!.name;
    }
  }

  void _saveNote() async {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty || _selectedCourseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap isi semua kolom!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final note = Note(
      courseId: _selectedCourseId!,
      courseName: _selectedCourseName!,
      title: _titleController.text,
      content: _contentController.text,
    );

    await _firebaseService.addNote(note);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan berhasil ditambahkan!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Catatan'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StreamBuilder<List<Course>>(
                stream: _firebaseService.getCourses(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  final courses = snapshot.data!;
                  
                  return DropdownButtonFormField<String>(
                    value: _selectedCourseId,
                    hint: const Text('Pilih Mata Kuliah'),
                    decoration: const InputDecoration(
                      labelText: 'Mata Kuliah',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.book),
                    ),
                    items: courses.map((course) {
                      return DropdownMenuItem<String>(
                        value: course.id,
                        child: Text(course.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCourseId = value;
                        _selectedCourseName = courses.firstWhere((c) => c.id == value).name;
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Catatan',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _contentController,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Isi Catatan',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _isLoading ? null : _saveNote,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Simpan Catatan', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}