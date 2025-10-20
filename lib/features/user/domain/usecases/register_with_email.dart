import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/user_profile.dart';
import '../repositories/user_repository.dart';

class RegisterUser {
  final UserRepository repository;

  RegisterUser(this.repository);

  Future<Either<Failure, UserProfile>> call({
    required String email,
    required String password,
    String? displayName,
    ExamLevel? examLevel,
    DateTime? examDate,
    UserRole? role, // accept role during registration (optional)
  }) {
    return repository.registerWithEmail(
      email: email,
      password: password,
      displayName: displayName,
      examLevel: examLevel,
      examDate: examDate,
      role: role,
    );
  }
}
