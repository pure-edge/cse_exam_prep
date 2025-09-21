import 'package:cse_exam_prep_app/features/user/data/datasources/user_remote_datasource_firebase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cse_exam_prep_app/features/user/data/repositories/user_repository_impl.dart';
import 'package:cse_exam_prep_app/features/user/domain/entities/user_profile.dart';

import 'firebase_test_helper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  const testEmail = 'test_user_integration@example.com';
  const testPassword = 'Password123!';

  late UserRemoteDataSourceFirebase remote;
  late UserRepositoryImpl repository;
  UserProfile? currentProfile;

  setUpAll(() async {
    // Initialize Firebase using the generated options then point to emulators.
    await setupFirebaseEmulator();

    remote = UserRemoteDataSourceFirebase(
      auth: fb_auth.FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    );
    repository = UserRepositoryImpl(remote: remote);

    print("We're here!!!");

    // Ensure a user exists: try register, if it fails try login.
    final registerRes = await repository.registerWithEmail(
      email: testEmail,
      password: testPassword,
      displayName: 'Integration Tester',
    );

    print("We're here!!!");

    await registerRes.fold(
      (failure) async {
        // registration failed - attempt login (user might already exist)
        final loginRes = await repository.loginWithEmail(
          email: testEmail,
          password: testPassword,
        );
        loginRes.fold(
          (l) => throw Exception(
            'Setup: could not create or login user: ${l.message}',
          ),
          (user) => currentProfile = user,
        );
      },
      (user) {
        currentProfile = user;
      },
    );
  });

  tearDownAll(() async {
    // sign out to leave emulator clean
    try {
      await repository.logout();
    } catch (_) {}
  });

  test('getCurrentUser returns signed in user profile', () async {
    final res = await repository.getCurrentUser();
    res.fold(
      (f) {
        fail('Expected current user but got failure: ${f.message}');
      },
      (user) {
        expect(user.email, testEmail);
        currentProfile = user;
      },
    );
  });

  test('loginWithEmail signs in user', () async {
    // First sign out to ensure login flow tested
    await repository.logout();

    final loginRes = await repository.loginWithEmail(
      email: testEmail,
      password: testPassword,
    );

    loginRes.fold(
      (f) {
        fail('Login failed: ${f.message}');
      },
      (user) {
        expect(user.email, testEmail);
        currentProfile = user;
      },
    );
  });

  test('updateProfile updates Firestore and returns updated profile', () async {
    if (currentProfile == null) {
      final cur = await repository.getCurrentUser();
      cur.fold((f) => fail('No current user'), (u) => currentProfile = u);
    }

    final newExamDate = DateTime.now().add(const Duration(days: 30));
    final updatedEntity = currentProfile!.copyWith(
      displayName: 'Updated Integration Tester',
      examLevel: ExamLevel.professional,
      examDate: newExamDate,
    );

    final updateRes = await repository.updateProfile(updatedEntity);
    updateRes.fold(
      (f) {
        fail('Update failed: ${f.message}');
      },
      (updated) {
        expect(updated.displayName, 'Updated Integration Tester');
        expect(updated.examLevel, ExamLevel.professional);
        // Compare date presence
        expect(updated.examDate != null, true);
      },
    );
  });

  test('logout signs out user and getCurrentUser returns failure', () async {
    final out = await repository.logout();
    out.fold((f) => fail('Logout failed: ${f.message}'), (_) => null);

    final cur = await repository.getCurrentUser();
    cur.fold(
      (f) {
        // expected: no user signed in
        expect(
          f.message.toLowerCase().contains('no user') ||
              f.message.toLowerCase().contains('not signed'),
          true,
        );
      },
      (u) {
        fail('Expected no current user after logout, but got one');
      },
    );
  });
}
