import 'package:flutter/material.dart';
import 'package:tugas_firebase_pab2/models/note.dart';
import 'package:tugas_firebase_pab2/services/firebase_service.dart';

class EditNoteScreen extends StatefulWidget {
  final Note note;

  const EditNoteScreen({super.key, required this.note});

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  final _newTitleController = TextEditingController();
  final _newContentController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _newTitleController.text = widget.note.title;
    _newContentController.text = widget.note.content;
  }

  void _updateNote() async {
    if (_newTitleController.text.isEmpty || _newContentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Harap isi semua kolom!')));
      return;
    }

    setState(() => _isLoading = true);

    final updatedNote = Note(
      courseId: widget.note.courseId, // ID dan Nama Course tidak diubah
      courseName: widget.note.courseName,
      title: _newTitleController.text,
      content: _newContentController.text,
    );

    await _firebaseService.updateNote(widget.note.id!, updatedNote);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Catatan berhasil diperbarui!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Catatan'),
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
                controller: TextEditingController(text: widget.note.title),
                readOnly: true,
                decoration: InputDecoration(labelText: 'Judul Lama', filled: true, fillColor: Colors.grey[200], border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(text: widget.note.content),
                readOnly: true,
                maxLines: 3,
                decoration: InputDecoration(labelText: 'Isi Lama', filled: true, fillColor: Colors.grey[200], border: const OutlineInputBorder()),
              ),
              
              const Divider(height: 40, thickness: 2),
              
              const Text('Data Baru', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              // DATA BARU
              TextField(
                controller: _newTitleController,
                decoration: const InputDecoration(labelText: 'Judul Baru', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newContentController,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Isi Baru', border: OutlineInputBorder()),
              ),
              
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
                  onPressed: _isLoading ? null : _updateNote,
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