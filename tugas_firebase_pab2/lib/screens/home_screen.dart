import 'package:flutter/material.dart';
import 'package:tugas_firebase_pab2/models/course.dart';
import 'package:tugas_firebase_pab2/services/firebase_service.dart';
import 'package:tugas_firebase_pab2/screens/tambah_course_screen.dart'; // File tambah mata kuliah milikmu
import 'package:tugas_firebase_pab2/screens/tambah_note_screen.dart'; // Sudah disesuaikan dengan namamu
import 'package:tugas_firebase_pab2/screens/note_detail_screen.dart';
import 'package:tugas_firebase_pab2/screens/edit_course_screen.dart';

class HomeScreen extends StatelessWidget {
  final FirebaseService _firebaseService = FirebaseService();

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Mata Kuliah'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Course>>(
        stream: _firebaseService.getCourses(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada mata kuliah. Yuk tambah!'));
          }

          final courses = snapshot.data!;
          return ListView.builder(
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 3,
                child: ListTile(
                  leading: const Icon(Icons.book, color: Colors.deepPurple),
                  title: Text(course.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Dosen: ${course.lecturer}'),
                  // TAMBAHKAN BAGIAN TRAILING INI:
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.grey),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(
                        builder: (context) => EditCourseScreen(course: course),
                      ));
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NoteDetailScreen(course: course),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      // 2 TOMBOL FULL DI BAWAH (DIBAGI 2)
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Tombol 1: Tambah Mata Kuliah
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        // Pastikan 'TambahCourseScreen' sesuai dengan nama Class di dalam tambah_course.dart kamu
                        MaterialPageRoute(builder: (context) => const TambahCourseScreen()), 
                      );
                    },
                    child: const Text('Tambah Mata Kuliah', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Tombol 2: Tambah Catatan
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        // Memanggil TambahNoteScreen yang baru saja kita sesuaikan
                        MaterialPageRoute(builder: (context) => const TambahNoteScreen()), 
                      );
                    },
                    child: const Text('Tambah Catatan', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}