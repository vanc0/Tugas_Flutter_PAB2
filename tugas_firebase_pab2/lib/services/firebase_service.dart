import 'package:firebase_database/firebase_database.dart';
import 'package:tugas_firebase_pab2/models/course.dart';
import 'package:tugas_firebase_pab2/models/note.dart';

class FirebaseService {
  // Inisialisasi referensi utama database
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  // ==========================================
  // FITUR MATA KULIAH
  // ==========================================
  
  // 1. CREATE data mata kuliah
  Future<void> tambahCourse(Course course) async {
    final newCourseRef = _db.child('courses').push(); // push() membuat ID unik otomatis
    await newCourseRef.set(course.toJson());
  }

  // 2. RETRIEVE data mata kuliah (menggunakan Stream agar realtime)
  Stream<List<Course>> getCourses() {
    return _db.child('courses').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      // Mengubah setiap baris data di Firebase menjadi list of Course
      return data.entries.map((e) => Course.fromJson(e.value, e.key)).toList();
    });
  }

  // ==========================================
  // FITUR CATATAN
  // ==========================================

  // 3. CREATE data catatan kuliah
  Future<void> addNote(Note note) async {
    final newNoteRef = _db.child('notes').push();
    
    // Siapkan data json, lalu tambahkan timestamp dari server Firebase
    final noteData = note.toJson();
    noteData['timestamp'] = ServerValue.timestamp; 
    
    await newNoteRef.set(noteData);
  }

  // 4. RETRIEVE data catatan kuliah
  Stream<List<Note>> getNotes() {
    return _db.child('notes').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      return data.entries.map((e) => Note.fromJson(e.value, e.key)).toList();
    });
  }

  // Update Mata Kuliah
  Future<void> updateCourse(String id, Course course) async {
    await _db.child('courses').child(id).update(course.toJson());
  }

  // Update Catatan
  Future<void> updateNote(String id, Note note) async {
    final noteData = note.toJson();
    noteData['timestamp'] = ServerValue.timestamp; // Memperbarui waktu edit terakhir
    await _db.child('notes').child(id).update(noteData);
  }
  Future<void> deleteNote(String id) async {
    await _db.child('notes').child(id).remove();
  }
}