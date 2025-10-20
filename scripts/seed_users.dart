import 'package:flutter/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cse_exam_prep_app/firebase_options.dart' as options;

/// WARNING: Writes to the Firebase project configured by firebase_options.dart.
/// Use only when you intend to seed that project.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: options.DefaultFirebaseOptions.currentPlatform,
  );

  final fb.FirebaseAuth auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final usersToCreate = [
    {
      'email': 'uat.user1@example.com',
      'password': 'UatPass123!',
      'displayName': 'UAT User One',
      'role': 'client',
    },
    {
      'email': 'uat.user2@example.com',
      'password': 'UatPass123!',
      'displayName': 'UAT User Two',
      'role': 'client',
    },
  ];

  for (final u in usersToCreate) {
    try {
      // Try to create user in Firebase Auth
      final userCred = await auth.createUserWithEmailAndPassword(
        email: u['email'] as String,
        password: u['password'] as String,
      );
      final user = userCred.user!;
      // Update user displayName
      await user.updateDisplayName(u['displayName'] as String);
      await user.reload();

      // Persist profile in Firestore under 'users' collection (id = uid)
      final profile = {
        'id': user.uid,
        'email': user.email,
        'displayName': u['displayName'],
        'role': u['role'],
        'createdAt': FieldValue.serverTimestamp(),
      };
      await firestore.collection('users').doc(user.uid).set(profile);

      print('Created user ${u['email']} uid=${user.uid}');
    } on fb.FirebaseAuthException catch (e) {
      // If user exists, try to find the user by email and ensure profile exists
      print('Auth create error for ${u['email']}: ${e.message}');
      try {
        // Using Admin SDK would be ideal; fallback: query users collection by email
        final snap = await firestore
            .collection('users')
            .where('email', isEqualTo: u['email'])
            .get();
        if (snap.docs.isEmpty) {
          // Can't recover reliably without admin rights; log and continue
          print(
            'No existing profile found for ${u['email']}. You may need to create it manually.',
          );
        } else {
          print('Profile already exists for ${u['email']}');
        }
      } catch (e) {
        print('Error checking existing profile: $e');
      }
    } catch (e) {
      print('Unexpected error creating user ${u['email']}: $e');
    }
  }

  print('Users seed complete.');
}
