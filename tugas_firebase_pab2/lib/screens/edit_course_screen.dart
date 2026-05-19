import 'package:flutter/material.dart';
import 'package:tugas_firebase_pab2/models/course.dart';
import 'package:tugas_firebase_pab2/services/firebase_service.dart';

class EditCourseScreen extends StatefulWidget {
  final Course course;

  const EditCourseScreen({super.key, required this.course});

  @override
  State<EditCourseScreen> createState() => _EditCourseScreenState();
}

class _EditCourseScreenState extends State<EditCourseScreen> {
  final _newNameController = TextEditingController();
  final _newLecturerController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Mengisi form baru dengan data lama sebagai nilai awal agar user tidak perlu mengetik ulang semuanya
    _newNameController.text = widget.course.name;
    _newLecturerController.text = widget.course.lecturer;
  }

  void _updateCourse() async {
    if (_newNameController.text.isEmpty || _newLecturerController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Harap isi semua kolom!')));
      return;
    }

    setState(() => _isLoading = true);

    final updatedCourse = Course(
      name: _newNameController.text,
      lecturer: _newLecturerController.text,
    );

    // Memanggil fungsi update berdasarkan ID course lama
    await _firebaseService.updateCourse(widget.course.id!, updatedCourse);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mata Kuliah berhasil diperbarui!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Mata Kuliah'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Data Lama (Tidak bisa diubah)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 8),
              // DATA LAMA
              TextField(
                controller: TextEditingController(text: widget.course.name),
                readOnly: true, // Tidak bisa disentuh/edit
                decoration: InputDecoration(
                  labelText: 'Nama Mata Kuliah Lama',
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(text: widget.course.lecturer),
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Nama Dosen Lama',
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: const OutlineInputBorder(),
                ),
              ),
              
              const Divider(height: 40, thickness: 2),
              
              const Text('Data Baru', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              // DATA BARU
              TextField(
                controller: _newNameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Mata Kuliah Baru',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newLecturerController,
                decoration: const InputDecoration(
                  labelText: 'Nama Dosen Baru',
                  border: OutlineInputBorder(),
                ),
              ),
              
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
                  onPressed: _isLoading ? null : _updateCourse,
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text('Simpan Perubahan', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}