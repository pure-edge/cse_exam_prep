import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cse_exam_prep_app/core/error/failure.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remote;

  UserRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, UserProfile>> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
    ExamLevel? examLevel,
    DateTime? examDate,
    UserRole? role,
  }) async {
    try {
      final userModel = await remote.createUserWithEmail(
        email: email,
        password: password,
        displayName: displayName,
        examLevel: examLevel,
        examDate: examDate,
        role: role,
      );
      return Right(userModel);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Authentication failed'));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userModel = await remote.signInWithEmail(
        email: email,
        password: password,
      );
      return Right(userModel);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Authentication failed'));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> signInWithGoogle() async {
    try {
      final userModel = await remote.signInWithGoogle();
      return Right(userModel);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Authentication failed'));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> signInWithFacebook() async {
    try {
      final userModel = await remote.signInWithFacebook();
      return Right(userModel);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Authentication failed'));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remote.signOut();
      return const Right(null);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Failed to sign out'));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> getCurrentUser() async {
    try {
      final userModel = await remote.getCurrentUser();
      if (userModel == null) {
        return Left(AuthFailure('No user signed in'));
      }
      return Right(userModel);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Failed to get current user'));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> updateProfile(
    UserProfile profile,
  ) async {
    try {
      final model = profile is UserModel
          ? profile
          : UserModel.fromEntity(profile);
      final updated = await remote.updateUserProfile(model);
      return Right(updated);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Failed to update profile'));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
