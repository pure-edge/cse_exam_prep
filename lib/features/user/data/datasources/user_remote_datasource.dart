import '../../domain/entities/user_profile.dart';
import '../models/user_model.dart';

abstract class UserRemoteDataSource {
  /// Create/register user with email/password and persist profile in Firestore.
  /// Throws Exception on failure.
  Future<UserModel> createUserWithEmail({
    required String email,
    required String password,
    String? displayName,
    ExamLevel? examLevel,
    DateTime? examDate,
    UserRole? role,
  });

  /// Sign in with email/password.
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  });

  /// Sign in with Google (implement with google_sign_in + firebase auth).
  Future<UserModel> signInWithGoogle();

  /// Sign in with Facebook (implement with flutter_facebook_auth + firebase auth).
  Future<UserModel> signInWithFacebook();

  /// Sign out current user.
  Future<void> signOut();

  /// Return current user profile if signed-in, otherwise null.
  Future<UserModel?> getCurrentUser();

  /// Update user profile in Firestore and optionally Firebase Auth profile.
  Future<UserModel> updateUserProfile(UserModel user);
}
