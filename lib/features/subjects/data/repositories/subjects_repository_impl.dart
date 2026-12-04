import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/subject.dart';
import '../../domain/repositories/subjects_repository.dart';
import '../firestore_support.dart';
import '../models/subject_model.dart';

class SubjectsRepositoryImpl implements SubjectsRepository {
  SubjectsRepositoryImpl(this._auth, this._firestore);

  static const _batchSize = 500;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _subjects => _firestore
      .collection('users')
      .doc(requireUid(_auth))
      .collection('subjects');

  @override
  Stream<List<Subject>> watchSubjects() async* {
    try {
      await for (final snapshot in _subjects.orderBy('createdAt').snapshots()) {
        yield [
          for (final doc in snapshot.docs)
            SubjectModel.fromMap(doc.id, doc.data()).toEntity(),
        ];
      }
    } on FirebaseException catch (e) {
      throw mapFirestoreException(e);
    }
  }

  @override
  Future<void> createSubject({required String name, required int colorValue}) {
    return awaitWrite(
      _subjects.add({
        'name': name,
        'colorValue': colorValue,
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<void> renameSubject({required String id, required String name}) {
    return awaitWrite(_subjects.doc(id).update({'name': name}));
  }

  @override
  Future<int> countNotes(String subjectId) async {
    try {
      final result = await _subjects
          .doc(subjectId)
          .collection('notes')
          .count()
          .get();
      return result.count ?? 0;
    } on FirebaseException catch (e) {
      throw mapFirestoreException(e);
    }
  }

  @override
  Future<void> deleteSubject(String id) async {
    final subject = _subjects.doc(id);
    try {
      while (true) {
        final page = await subject.collection('notes').limit(_batchSize).get();
        if (page.docs.isEmpty) break;
        final batch = _firestore.batch();
        for (final doc in page.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    } on FirebaseException catch (e) {
      throw mapFirestoreException(e);
    }
    await awaitWrite(subject.delete());
  }
}
