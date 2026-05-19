class Course {
  String? id; // ID unik dari Firebase
  String name;
  String lecturer;

  Course({this.id, required this.name, required this.lecturer});

  // Mengubah objek Dart menjadi format JSON (Map) untuk disimpan ke Firebase
  Map<String, dynamic> toJson() => {
    'name': name,
    'lecturer': lecturer,
  };

  // Mengubah data JSON dari Firebase menjadi objek Dart
  factory Course.fromJson(Map<dynamic, dynamic> json, String id) {
    return Course(
      id: id,
      name: json['name'] ?? '',
      lecturer: json['lecturer'] ?? '',
    );
  }
}