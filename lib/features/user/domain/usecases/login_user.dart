import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/user_profile.dart';
import '../repositories/user_repository.dart';

class LoginUser {
  final UserRepository repository;

  LoginUser(this.repository);

  Future<Either<Failure, UserProfile>> call({
    required String email,
    required String password,
  }) {
    return repository.loginWithEmail(email: email, password: password);
  }
}
