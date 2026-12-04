import 'package:equatable/equatable.dart';

class Note extends Equatable {
  const Note({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    required this.updatedAt,
    this.summary,
    this.summaryUpdatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
    id,
    subjectId,
    title,
    content,
    summary,
    summaryUpdatedAt,
    updatedAt,
  ];
}
