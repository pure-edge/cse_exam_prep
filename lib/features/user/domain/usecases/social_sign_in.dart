import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/user_profile.dart';
import '../repositories/user_repository.dart';

class SignInWithGoogle {
  final UserRepository repository;
  SignInWithGoogle(this.repository);

  Future<Either<Failure, UserProfile>> call() {
    return repository.signInWithGoogle();
  }
}

class SignInWithFacebook {
  final UserRepository repository;
  SignInWithFacebook(this.repository);

  Future<Either<Failure, UserProfile>> call() {
    return repository.signInWithFacebook();
  }
}
