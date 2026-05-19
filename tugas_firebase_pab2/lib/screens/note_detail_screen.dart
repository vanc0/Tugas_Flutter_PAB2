import 'package:flutter/material.dart';
import 'package:tugas_firebase_pab2/models/course.dart';
import 'package:tugas_firebase_pab2/models/note.dart';
import 'package:tugas_firebase_pab2/services/firebase_service.dart';
import 'package:tugas_firebase_pab2/screens/edit_note_screen.dart';

// Menyiapkan 3 status untuk pengurutan
enum SortType { defaultSort, az, za }

class NoteDetailScreen extends StatefulWidget {
  final Course course;

  const NoteDetailScreen({super.key, required this.course});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  // Variabel untuk fitur Search
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Variabel untuk fitur Sort
  SortType _currentSort = SortType.defaultSort;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        // Jika sedang mencari, tampilkan textfield. Jika tidak, tampilkan judul biasa.
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Cari judul catatan...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase(); // Simpan teks pencarian
                  });
                },
              )
            : Text('Catatan: ${widget.course.name}'),
        actions: [
          // TOMBOL KIRI: SORTING (Pengurutan)
          IconButton(
            icon: Icon(
              _currentSort == SortType.defaultSort
                  ? Icons.sort
                  : (_currentSort == SortType.az ? Icons.arrow_downward : Icons.arrow_upward),
            ),
            tooltip: 'Urutkan Catatan',
            onPressed: () {
              setState(() {
                // Logika perpindahan: Default -> A-Z -> Z-A -> kembali ke Default
                if (_currentSort == SortType.defaultSort) {
                  _currentSort = SortType.az;
                } else if (_currentSort == SortType.az) {
                  _currentSort = SortType.za;
                } else {
                  _currentSort = SortType.defaultSort;
                }
              });
            },
          ),
          // TOMBOL KANAN: SEARCH (Pencarian)
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            tooltip: 'Cari Catatan',
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  // Jika ditutup, bersihkan pencarian
                  _isSearching = false;
                  _searchController.clear();
                  _searchQuery = '';
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Note>>(
        stream: _firebaseService.getNotes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada catatan untuk mata kuliah ini.'));
          }

          // 1. FILTER BERDASARKAN MATA KULIAH (Default)
          var notes = snapshot.data!.where((note) => note.courseId == widget.course.id).toList();

          // 2. FILTER BERDASARKAN PENCARIAN
          if (_searchQuery.isNotEmpty) {
            notes = notes.where((note) => note.title.toLowerCase().contains(_searchQuery)).toList();
          }

          // 3. PENGURUTAN (SORTING)
          if (_currentSort == SortType.az) {
            notes.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
          } else if (_currentSort == SortType.za) {
            notes.sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
          }
          // Jika SortType.defaultSort, biarkan sesuai urutan asli dari Firebase

          if (notes.isEmpty) {
            return const Center(child: Text('Catatan tidak ditemukan.'));
          }

          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];

              final date = note.timestamp != null
                  ? DateTime.fromMillisecondsSinceEpoch(note.timestamp!)
                  : DateTime.now();
              final formattedDate = date.toString().substring(0, 16);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 3,
                child: ListTile(
                  title: Text(note.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(note.content),
                      const SizedBox(height: 8),
                      Text('🕒 $formattedDate', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  // Menggunakan Row agar tombol Edit dan Hapus bisa bersebelahan
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_note, color: Colors.deepPurple),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditNoteScreen(note: note),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _showDeleteConfirmation(context, note); // Memanggil Pop-Up
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Fungsi untuk memunculkan Pop-Up Konfirmasi Hapus
  void _showDeleteConfirmation(BuildContext context, Note note) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Catatan?'),
          content: Text('Apakah kamu yakin ingin menghapus catatan "${note.title}"? Tindakan ini tidak dapat dibatalkan.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext); // Tutup pop-up tanpa melakukan apa-apa
              },
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              onPressed: () async {
                Navigator.pop(dialogContext); // Tutup pop-up dulu
                await _firebaseService.deleteNote(note.id!); // Eksekusi hapus di Firebase
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Catatan berhasil dihapus')),
                  );
                }
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }
}