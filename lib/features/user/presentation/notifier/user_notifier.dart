import 'package:cse_exam_prep_app/features/user/domain/usecases/logout_user.dart';
import 'package:cse_exam_prep_app/features/user/domain/usecases/social_sign_in.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/register_with_email.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../../../core/error/failure.dart';
import '../state/user_state.dart';

class UserNotifier extends StateNotifier<UserState> {
  // All domain usecases present as attributes
  final RegisterWithEmail registerWithEmail;
  final SignInWithEmail loginWithEmail;
  final SignInWithGoogle signInWithGoogle;
  final SignInWithFacebook signInWithFacebook;
  final LogoutUser logoutUser;
  final GetCurrentUser getCurrentUserUsecase;
  // final UpdateUserProfile updateUserProfile; TODO: implement update profile usecase

  UserNotifier({
    required this.registerWithEmail,
    required this.loginWithEmail,
    required this.signInWithGoogle,
    required this.signInWithFacebook,
    required this.logoutUser,
    required this.getCurrentUserUsecase,
    //required this.updateUserProfile,
  }) : super(const UserState());

  // Register
  Future<void> register({
    required String email,
    required String password,
    String? displayName,
    ExamLevel? examLevel,
    DateTime? examDate,
    UserRole? role,
  }) async {
    state = state.copyWith(status: UserStatus.loading, errorMessage: null);
    final result = await registerWithEmail(
      email: email,
      password: password,
      displayName: displayName,
      examLevel: examLevel,
      examDate: examDate,
      role: role,
    );
    result.fold(
      (Failure f) => state = state.copyWith(
        status: UserStatus.error,
        errorMessage: f.message,
      ),
      (UserProfile u) =>
          state = state.copyWith(status: UserStatus.authenticated, user: u),
    );
  }

  // Login with email
  Future<void> loginWithCredentials({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: UserStatus.loading, errorMessage: null);
    final result = await loginWithEmail(email: email, password: password);
    result.fold(
      (Failure f) => state = state.copyWith(
        status: UserStatus.error,
        errorMessage: f.message,
      ),
      (UserProfile u) =>
          state = state.copyWith(status: UserStatus.authenticated, user: u),
    );
  }

  // Sign in with Google
  Future<void> signInGoogle() async {
    state = state.copyWith(status: UserStatus.loading, errorMessage: null);
    final result = await signInWithGoogle();
    result.fold(
      (Failure f) => state = state.copyWith(
        status: UserStatus.error,
        errorMessage: f.message,
      ),
      (UserProfile u) =>
          state = state.copyWith(status: UserStatus.authenticated, user: u),
    );
  }

  // Sign in with Facebook
  Future<void> signInFacebook() async {
    state = state.copyWith(status: UserStatus.loading, errorMessage: null);
    final result = await signInWithFacebook();
    result.fold(
      (Failure f) => state = state.copyWith(
        status: UserStatus.error,
        errorMessage: f.message,
      ),
      (UserProfile u) =>
          state = state.copyWith(status: UserStatus.authenticated, user: u),
    );
  }

  // Get current user
  Future<void> loadCurrentUser() async {
    state = state.copyWith(status: UserStatus.loading, errorMessage: null);
    final result = await getCurrentUserUsecase();
    result.fold(
      (Failure f) => state = state.copyWith(
        status: UserStatus.unauthenticated,
        errorMessage: f.message,
        user: null,
      ),
      (UserProfile? u) {
        if (u == null) {
          state = state.copyWith(
            status: UserStatus.unauthenticated,
            user: null,
          );
        } else {
          state = state.copyWith(status: UserStatus.authenticated, user: u);
        }
      },
    );
  }

  /* TODO: Update profile
  Future<void> updateProfile(UserProfile profile) async {
    state = state.copyWith(status: UserStatus.loading, errorMessage: null);
    final result = await updateUserProfile(profile: profile);
    result.fold(
      (Failure f) => state = state.copyWith(
        status: UserStatus.error,
        errorMessage: f.message,
      ),
      (UserProfile u) =>
          state = state.copyWith(status: UserStatus.authenticated, user: u),
    );
  }
  */

  // Logout
  Future<void> logout() async {
    state = state.copyWith(status: UserStatus.loading, errorMessage: null);
    final result = await logoutUser();
    result.fold(
      (Failure f) => state = state.copyWith(
        status: UserStatus.error,
        errorMessage: f.message,
      ),
      (_) => state = state.copyWith(
        status: UserStatus.unauthenticated,
        user: null,
      ),
    );
  }
}
