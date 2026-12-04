import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/subject.dart';

class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
  });

  factory SubjectModel.fromMap(String id, Map<String, dynamic> map) {
    return SubjectModel(
      id: id,
      name: map['name'] as String? ?? '',
      colorValue: map['colorValue'] as int? ?? 0,
      // Null while a server timestamp is still pending (local write).
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  final String id;
  final String name;
  final int colorValue;
  final DateTime createdAt;

  Subject toEntity() =>
      Subject(id: id, name: name, colorValue: colorValue, createdAt: createdAt);
}
