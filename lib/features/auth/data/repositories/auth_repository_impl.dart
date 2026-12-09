import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/app_user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Firebase signs a new account in before its profile is written. Until
  /// `register` finishes, report nobody as signed in, so the router stays on
  /// the Register screen and a failure can be shown there (spec F1 § 7).
  bool _registering = false;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  AppUser _toEntity(User user) => AppUserModel(
    id: user.uid,
    email: user.email ?? '',
    displayName: user.displayName ?? '',
  ).toEntity();

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(
    (user) => user == null ? null : _toEntity(user),
  );

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    return user == null || _registering ? null : _toEntity(user);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _toEntity(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw _mapSignInError(e);
    }
  }

  @override
  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    _registering = true;
    try {
      return await _createAccount(displayName, email, password);
    } finally {
      _registering = false;
    }
  }

  Future<AppUser> _createAccount(
    String displayName,
    String email,
    String password,
  ) async {
    final User user;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      user = credential.user!;
    } on FirebaseAuthException catch (e) {
      throw _mapRegisterError(e);
    }

    final model = AppUserModel(
      id: user.uid,
      email: email,
      displayName: displayName,
    );
    try {
      await _writeProfile(model);
      await user.updateDisplayName(displayName);
      return model.toEntity();
    } on FirebaseException catch (_) {
      // No half-created profile: remove the account and surface an error.
      await _rollbackRegistration(user);
      throw const NetworkFailure('Could not create your profile. Try again.');
    }
  }

  Future<void> _writeProfile(AppUserModel model) async {
    final data = {...model.toMap(), 'createdAt': FieldValue.serverTimestamp()};
    try {
      await _userDoc(model.id).set(data);
    } on FirebaseException {
      // Retry once (spec § 7).
      await _userDoc(model.id).set(data);
    }
  }

  Future<void> _rollbackRegistration(User user) async {
    try {
      await user.delete();
    } on FirebaseException {
      // Fall through to sign out below.
    }
    await _auth.signOut();
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Same outcome whether or not the account exists (AC9).
      if (e.code == 'user-not-found') return;
      throw _mapCommonError(e) ?? const AuthFailure('Something went wrong.');
    }
  }

  @override
  Future<AppUser> updateDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthFailure('You are signed out.');
    try {
      await _userDoc(user.uid).update({'displayName': displayName});
      await user.updateDisplayName(displayName);
      return AppUser(
        id: user.uid,
        email: user.email ?? '',
        displayName: displayName,
      );
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  Failure _mapFirebaseException(FirebaseException e) {
    if (e.code == 'unavailable') {
      return const NetworkFailure('No connection. Try again.');
    }
    return const AuthFailure('Something went wrong. Try again.');
  }

  Failure? _mapCommonError(FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return const NetworkFailure('No connection. Try again.');
      case 'too-many-requests':
        return const AuthFailure('Too many attempts. Wait a moment.');
    }
    return null;
  }

  Failure _mapSignInError(FirebaseAuthException e) {
    final common = _mapCommonError(e);
    if (common != null) return common;
    // Never reveal which of email / password is wrong (AC5).
    return const AuthFailure('Wrong email or password');
  }

  Failure _mapRegisterError(FirebaseAuthException e) {
    final common = _mapCommonError(e);
    if (common != null) return common;
    switch (e.code) {
      case 'email-already-in-use':
        return const AuthFailure('This email is already used');
      case 'weak-password':
        return const AuthFailure('Choose a stronger password');
      case 'invalid-email':
        return const AuthFailure('Enter a valid email');
    }
    return const AuthFailure('Could not create your account. Try again.');
  }
}
