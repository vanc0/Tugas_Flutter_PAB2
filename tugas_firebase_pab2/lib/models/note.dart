class Note {
  String? id;
  String courseId;
  String courseName;
  String title;
  String content;
  int? timestamp; // Bisa null saat baru dibuat, karena akan diisi oleh Firebase Server

  Note({
    this.id,
    required this.courseId,
    required this.courseName,
    required this.title,
    required this.content,
    this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'courseId': courseId,
    'courseName': courseName,
    'title': title,
    'content': content,
    // Timestamp tidak dimasukkan di sini karena kita akan pakai ServerValue dari Firebase
  };

  factory Note.fromJson(Map<dynamic, dynamic> json, String id) {
    return Note(
      id: id,
      courseId: json['courseId'] ?? '',
      courseName: json['courseName'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      timestamp: json['timestamp'] ?? 0,
    );
  }
}