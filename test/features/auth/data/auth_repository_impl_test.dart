// Firestore's reference types are sealed; mocking them is fine in a test.
// ignore_for_file: subtype_of_sealed_class

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockCredential extends Mock implements UserCredential {}

class MockFirestore extends Mock implements FirebaseFirestore {}

class MockCollection extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

class MockDocument extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

void main() {
  late MockAuth auth;
  late MockUser user;
  late MockDocument document;
  late Completer<void> profileWrite;
  late AuthRepositoryImpl repository;

  setUp(() {
    auth = MockAuth();
    user = MockUser();
    document = MockDocument();
    profileWrite = Completer<void>();
    final firestore = MockFirestore();
    final collection = MockCollection();
    final credential = MockCredential();

    when(() => user.uid).thenReturn('u1');
    when(() => user.email).thenReturn('a@b.co');
    when(() => user.displayName).thenReturn('Ada');
    when(() => user.updateDisplayName(any())).thenAnswer((_) async {});
    when(() => user.delete()).thenAnswer((_) async {});
    when(() => credential.user).thenReturn(user);
    // Firebase signs the new account in as soon as it is created.
    when(() => auth.currentUser).thenReturn(user);
    when(
      () => auth.createUserWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => credential);
    when(() => auth.signOut()).thenAnswer((_) async {});
    when(() => firestore.collection('users')).thenReturn(collection);
    when(() => collection.doc('u1')).thenReturn(document);

    repository = AuthRepositoryImpl(auth, firestore);
  });

  Future<void> register() => repository.register(
    displayName: 'Ada',
    email: 'a@b.co',
    password: 'password1',
  );

  test('is not signed in until the profile is saved', () async {
    when(() => document.set(any())).thenAnswer((_) => profileWrite.future);

    final pending = register();
    await pumpEventQueue();
    expect(repository.currentUser, isNull);

    profileWrite.complete();
    await pending;
    expect(repository.currentUser?.id, 'u1');
  });

  test('a failed profile write removes the account and throws', () async {
    when(() => document.set(any()))
        .thenThrow(FirebaseException(plugin: 'cloud_firestore'));

    await expectLater(register(), throwsA(isA<NetworkFailure>()));

    verify(() => user.delete()).called(1);
    verify(() => auth.signOut()).called(1);
  });
}
