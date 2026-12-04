import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../firestore_support.dart';
import '../models/note_model.dart';

class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _notes(String subjectId) =>
      _firestore
          .collection('users')
          .doc(requireUid(_auth))
          .collection('subjects')
          .doc(subjectId)
          .collection('notes');

  @override
  Stream<List<Note>> watchNotes(String subjectId) async* {
    try {
      await for (final snapshot in _notes(
        subjectId,
      ).orderBy('updatedAt', descending: true).snapshots()) {
        yield [
          for (final doc in snapshot.docs)
            NoteModel.fromMap(doc.id, subjectId, doc.data()).toEntity(),
        ];
      }
    } on FirebaseException catch (e) {
      throw mapFirestoreException(e);
    }
  }

  @override
  Future<Note> getNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      final doc = await _notes(subjectId).doc(noteId).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        throw const NotFoundFailure('This note was deleted');
      }
      return NoteModel.fromMap(doc.id, subjectId, data).toEntity();
    } on FirebaseException catch (e) {
      throw mapFirestoreException(e);
    }
  }

  @override
  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  }) {
    return awaitWrite(
      _notes(subjectId).add({
        'title': title,
        'content': content,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) {
    return awaitWrite(
      _notes(subjectId).doc(noteId).update({
        'title': title,
        'content': content,
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  }) {
    return awaitWrite(
      _notes(subjectId).doc(noteId).update({
        'summary': summary,
        'summaryUpdatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<void> deleteNote({required String subjectId, required String noteId}) {
    return awaitWrite(_notes(subjectId).doc(noteId).delete());
  }
}
