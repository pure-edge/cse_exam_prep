import 'package:flutter/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cse_exam_prep_app/firebase_options.dart';
import 'package:cse_exam_prep_app/features/user/data/datasources/user_remote_datasource_firebase.dart';
import 'package:cse_exam_prep_app/features/user/domain/entities/user_profile.dart';

/// Script to create a dummy user in Firebase Authentication and Firestore
/// using the app's RemoteDataSource implementation.
/// WARNING: This will write to whatever Firebase project your firebase_options points to.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final remote = UserRemoteDataSourceFirebase(
    auth: fb.FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
  );

  const email = 'jeannes.thepsen@gmail.com';
  const password = 'Password123!';
  const displayName = 'Stephen Janseen Balo';

  try {
    final userModel = await remote.createUserWithEmail(
      email: email,
      password: password,
      displayName: displayName,
      examLevel: ExamLevel.professional,
      examDate: DateTime.now().add(Duration(days: 30)),
      role: UserRole.client,
    );

    print('Created user: id=${userModel.id}, email=${userModel.email}');
  } catch (e, st) {
    print('Error creating dummy user: $e\n$st');
  } finally {
    // optional: sign out the created user
    try {
      await fb.FirebaseAuth.instance.signOut();
    } catch (_) {}
  }
}
