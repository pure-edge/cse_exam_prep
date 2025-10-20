import 'package:cse_exam_prep_app/features/user/domain/usecases/logout_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/datasources/user_remote_datasource.dart';
import '../../data/datasources/user_remote_datasource_firebase.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/repositories/user_repository.dart';

import '../../domain/usecases/register_with_email.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/social_sign_in.dart';

import '../notifier/user_notifier.dart';
import '../state/user_state.dart';

/// Firebase SDK providers
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);
final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

/// Remote datasource (Firebase implementation)
final userRemoteDataSourceProvider = Provider<UserRemoteDataSource>((ref) {
  return UserRemoteDataSourceFirebase(
    auth: ref.read(firebaseAuthProvider),
    firestore: ref.read(firestoreProvider),
  );
});

/// Repository
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(remote: ref.read(userRemoteDataSourceProvider));
});

/// Usecases (constructed with repository)
final registerWithEmailProvider = Provider<RegisterWithEmail>((ref) {
  return RegisterWithEmail(ref.read(userRepositoryProvider));
});
final loginWithEmailProvider = Provider<SignInWithEmail>((ref) {
  return SignInWithEmail(ref.read(userRepositoryProvider));
});
final signInWithGoogleProvider = Provider<SignInWithGoogle>((ref) {
  return SignInWithGoogle(ref.read(userRepositoryProvider));
});
final signInWithFacebookProvider = Provider<SignInWithFacebook>((ref) {
  return SignInWithFacebook(ref.read(userRepositoryProvider));
});
final logoutProvider = Provider<LogoutUser>((ref) {
  return LogoutUser(ref.read(userRepositoryProvider));
});
final getCurrentUserProvider = Provider<GetCurrentUser>((ref) {
  return GetCurrentUser(ref.read(userRepositoryProvider));
});
/* TODO: Update profile
final updateUserProfileProvider = Provider<UpdateUserProfile>((ref) {
  return UpdateUserProfile(ref.read(userRepositoryProvider));
});
*/

/// StateNotifier provider (exposes UserState)
final userNotifierProvider = StateNotifierProvider<UserNotifier, UserState>((
  ref,
) {
  return UserNotifier(
    registerWithEmail: ref.read(registerWithEmailProvider),
    loginWithEmail: ref.read(loginWithEmailProvider),
    signInWithGoogle: ref.read(signInWithGoogleProvider),
    signInWithFacebook: ref.read(signInWithFacebookProvider),
    logoutUser: ref.read(logoutProvider),
    getCurrentUserUsecase: ref.read(getCurrentUserProvider),
    // updateUserProfile: ref.read(updateUserProfileProvider),
  );
});
