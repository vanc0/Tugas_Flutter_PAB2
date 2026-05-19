import 'package:flutter/material.dart';
import 'package:tugas_firebase_pab2/models/course.dart';
import 'package:tugas_firebase_pab2/services/firebase_service.dart';

class TambahCourseScreen extends StatefulWidget {
  const TambahCourseScreen({super.key});

  @override
  State<TambahCourseScreen> createState() => _TambahCourseScreenState();
}

class _TambahCourseScreenState extends State<TambahCourseScreen> {
  final _nameController = TextEditingController();
  final _lecturerController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();
  bool _isLoading = false;

  void _saveCourse() async {
    // Validasi form kosong
    if (_nameController.text.isEmpty || _lecturerController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap isi semua kolom!')),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    // Memasukkan data ke model
    final course = Course(
      name: _nameController.text,
      lecturer: _lecturerController.text,
    );

    // Menyimpan ke Firebase
    await _firebaseService.tambahCourse(course);
    
    if (mounted) {
      Navigator.pop(context); // Menutup layar setelah berhasil simpan
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mata Kuliah berhasil ditambahkan!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Mata Kuliah'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Mata Kuliah',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _lecturerController,
              decoration: const InputDecoration(
                labelText: 'Nama Dosen',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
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
                onPressed: _isLoading ? null : _saveCourse,
                child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text('Simpan Mata Kuliah', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}