import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_profile.dart';
import 'user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRemoteDataSourceFirebase implements UserRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final String usersCollection;

  UserRemoteDataSourceFirebase({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    this.usersCollection = 'users',
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<UserModel> createUserWithEmail({
    required String email,
    required String password,
    String? displayName,
    ExamLevel? examLevel,
    DateTime? examDate,
    UserRole? role,
  }) async {
    final UserCredential cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = cred.user!.uid;

    // update displayName on FirebaseAuth profile if provided
    if (displayName != null && displayName.isNotEmpty) {
      await cred.user!.updateDisplayName(displayName);
    }

    final now = DateTime.now();

    final userModel = UserModel(
      id: uid,
      email: email,
      displayName: displayName,
      photoUrl: cred.user?.photoURL,
      examLevel: examLevel,
      examDate: examDate,
      createdAt: now,
      updatedAt: now,
      role: role ?? UserRole.client,
    );

    await _firestore
        .collection(usersCollection)
        .doc(uid)
        .set(userModel.toMap());

    return userModel;
  }

  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final UserCredential cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = cred.user!.uid;
    final doc = await _firestore.collection(usersCollection).doc(uid).get();

    if (!doc.exists) {
      // if profile doc missing, create a minimal one
      final now = DateTime.now();
      final userModel = UserModel(
        id: uid,
        email: email,
        displayName: cred.user?.displayName,
        photoUrl: cred.user?.photoURL,
        createdAt: now,
        updatedAt: now,
        role: UserRole.client,
      );
      await _firestore
          .collection(usersCollection)
          .doc(uid)
          .set(userModel.toMap());
      return userModel;
    }

    return UserModel.fromFirestore(doc);
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _firestore
        .collection(usersCollection)
        .doc(user.uid)
        .get();
    if (!doc.exists) {
      // return minimal model from auth profile
      return UserModel(
        id: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
        createdAt: null,
        updatedAt: null,
        role: UserRole.client,
      );
    }
    return UserModel.fromFirestore(doc);
  }

  @override
  Future<UserModel> updateUserProfile(UserModel user) async {
    final now = DateTime.now();

    // update Firebase Auth profile for displayName/photoUrl if present
    final current = _auth.currentUser;
    if (current != null && current.uid == user.id) {
      if (user.displayName != null && user.displayName != current.displayName) {
        await current.updateDisplayName(user.displayName);
      }
      if (user.photoUrl != null && user.photoUrl != current.photoURL) {
        await current.updatePhotoURL(user.photoUrl);
      }
    }

    final map = user.toMap();
    map['updatedAt'] = Timestamp.fromDate(now);
    await _firestore
        .collection(usersCollection)
        .doc(user.id)
        .set(map, SetOptions(merge: true));

    final doc = await _firestore.collection(usersCollection).doc(user.id).get();
    return UserModel.fromFirestore(doc);
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    // TODO: implement with google_sign_in + FirebaseAuth
    // Add dependency google_sign_in and implement sign in flow then create/fetch Firestore profile.
    throw UnimplementedError(
      'Google sign-in not implemented. Add google_sign_in to pubspec and implement.',
    );
  }

  @override
  Future<UserModel> signInWithFacebook() async {
    // TODO: implement with flutter_facebook_auth + FirebaseAuth
    throw UnimplementedError(
      'Facebook sign-in not implemented. Add flutter_facebook_auth to pubspec and implement.',
    );
  }
}
