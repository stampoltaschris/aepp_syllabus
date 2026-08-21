import 'package:cloud_firestore/cloud_firestore.dart';

class SubTask {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime? taughtAt;

  SubTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.taughtAt,
  });

  factory SubTask.fromMap(Map<String, dynamic> map, String docId) {
    return SubTask(
      id: docId,
      title: map['title'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
      taughtAt: map['taughtAt'] != null
          ? (map['taughtAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isCompleted': isCompleted,
      'taughtAt': taughtAt != null ? Timestamp.fromDate(taughtAt!) : null,
    };
  }
}
