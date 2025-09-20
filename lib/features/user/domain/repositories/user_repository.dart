import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/user_profile.dart';

abstract class UserRepository {
  /// Registers a new user with email & password and returns the created profile.
  /// Optional [role] can be provided (defaults to client in the entity).
  Future<Either<Failure, UserProfile>> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
    ExamLevel? examLevel,
    DateTime? examDate,
    UserRole? role,
  });

  /// Signs in using email & password.
  Future<Either<Failure, UserProfile>> loginWithEmail({
    required String email,
    required String password,
  });

  /// Sign in with Google provider.
  Future<Either<Failure, UserProfile>> signInWithGoogle();

  /// Sign in with Facebook provider.
  Future<Either<Failure, UserProfile>> signInWithFacebook();

  /// Logs out current user.
  Future<Either<Failure, void>> logout();

  /// Returns the currently signed-in user (if any).
  Future<Either<Failure, UserProfile>> getCurrentUser();

  /// Update user profile fields (exam level/date, display name, photo, role, etc.)
  Future<Either<Failure, UserProfile>> updateProfile(UserProfile profile);
}
