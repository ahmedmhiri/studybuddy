import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/error/failure.dart';

/// Shared helpers for the Firestore repositories of this feature.
String requireUid(FirebaseAuth auth) {
  final uid = auth.currentUser?.uid;
  if (uid == null) throw const AuthFailure('You are signed out.');
  return uid;
}

Failure mapFirestoreException(FirebaseException e) {
  if (e.code == 'unavailable') {
    return const NetworkFailure('No connection. Try again.');
  }
  return const NetworkFailure('Something went wrong. Try again.');
}

/// Offline, Firestore queues writes and the returned future only completes
/// once the server acknowledges them. After a short wait we treat the write as
/// queued (spec § 7: no error for queued writes); real errors still surface.
Future<void> awaitWrite(Future<void> write) async {
  try {
    await write.timeout(const Duration(seconds: 4));
  } on TimeoutException {
    // Queued by Firestore; it will sync when the connection returns.
  } on FirebaseException catch (e) {
    throw mapFirestoreException(e);
  }
}
