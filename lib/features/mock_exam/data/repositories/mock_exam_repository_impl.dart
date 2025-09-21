import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import '../../../../core/error/failure.dart';
import '../../domain/entities/exam_type.dart';
import '../../domain/entities/mock_exam.dart';
import '../../domain/entities/exam_submission.dart';
import '../../domain/entities/exam_result.dart';
import '../../domain/repositories/mock_exam_repository.dart';
import '../datasources/mock_exam_remote_datasource.dart';

class MockExamRepositoryImpl implements MockExamRepository {
  final MockExamRemoteDataSource remote;

  MockExamRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, MockExam>> fetchMockExam({
    required ExamType type,
    int? numQuestions,
  }) async {
    try {
      final mock = await remote.fetchMockExam(
        type: type,
        numQuestions: numQuestions,
      );
      return Right(mock);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Auth error'));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ExamResult>> submitExam(
    ExamSubmission submission,
  ) async {
    try {
      final res = await remote.submitExam(submission);
      return Right(res);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Auth error'));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ExamResult>> getExamResult(String attemptId) async {
    try {
      final res = await remote.getExamResult(attemptId);
      return Right(res);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Auth error'));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ExamResult>>> fetchUserAttempts({
    required String userId,
    int? limit,
  }) async {
    try {
      final list = await remote.fetchUserAttempts(userId: userId, limit: limit);
      return Right(list);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Auth error'));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
