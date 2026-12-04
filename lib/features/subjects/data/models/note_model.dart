import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/note.dart';

class NoteModel {
  const NoteModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    required this.updatedAt,
    this.summary,
    this.summaryUpdatedAt,
  });

  factory NoteModel.fromMap(
    String id,
    String subjectId,
    Map<String, dynamic> map,
  ) {
    return NoteModel(
      id: id,
      subjectId: subjectId,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      summary: map['summary'] as String?,
      summaryUpdatedAt: (map['summaryUpdatedAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final DateTime updatedAt;

  Note toEntity() => Note(
    id: id,
    subjectId: subjectId,
    title: title,
    content: content,
    summary: summary,
    summaryUpdatedAt: summaryUpdatedAt,
    updatedAt: updatedAt,
  );
}
