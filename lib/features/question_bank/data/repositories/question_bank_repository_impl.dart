import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/failure.dart';
import '../../../mock_exam/data/models/question_model.dart';
import '../../../mock_exam/domain/entities/category.dart';
import '../../domain/entities/practice_answer.dart';
import '../../domain/entities/practice_progress.dart';
import '../../domain/repositories/question_bank_repository.dart';
import '../datasources/question_bank_remote_datasource.dart';

class QuestionBankRepositoryImpl implements QuestionBankRepository {
  final QuestionBankRemoteDataSource remote;
  final int _progressFetchLimit;

  QuestionBankRepositoryImpl({
    required this.remote,
    int progressFetchLimit = 1000,
  }) : _progressFetchLimit = progressFetchLimit;

  @override
  Future<Either<Failure, List<QuestionModel>>> fetchQuestionsByCategory({
    required QuestionCategory category,
    int? limit,
    int? offset,
  }) async {
    try {
      final list = await remote.fetchQuestionsByCategory(
        category: category,
        limit: limit,
        offset: offset,
      );
      return Right(list);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, QuestionModel>> getQuestionById(
    String questionId,
  ) async {
    try {
      final q = await remote.getQuestionById(questionId);
      return Right(q);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PracticeAnswer>> submitPracticeAnswer({
    required String userId,
    required String questionId,
    required String selectedOptionId,
  }) async {
    try {
      final res = await remote.submitPracticeAnswer(
        userId: userId,
        questionId: questionId,
        selectedOptionId: selectedOptionId,
      );
      return Right(res);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markQuestionForReview({
    required String userId,
    required String questionId,
  }) async {
    try {
      await remote.markQuestionForReview(
        userId: userId,
        questionId: questionId,
      );
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> unmarkQuestionForReview({
    required String userId,
    required String questionId,
  }) async {
    try {
      await remote.unmarkQuestionForReview(
        userId: userId,
        questionId: questionId,
      );
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<QuestionModel>>> getMarkedQuestions({
    required String userId,
    int? limit,
    int? offset,
  }) async {
    try {
      final list = await remote.getMarkedQuestions(
        userId: userId,
        limit: limit,
        offset: offset,
      );
      return Right(list);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PracticeProgress>> getPracticeProgress({
    required String userId,
  }) async {
    try {
      // fetch attempts and compute aggregated progress client-side
      final attempts = await remote.fetchPracticeAttempts(
        userId: userId,
        limit: _progressFetchLimit,
      );
      int total = attempts.length;
      int correct = attempts.where((a) => a.isCorrect).length;
      final Map<QuestionCategory, int> attemptsByCat = {};
      final Map<QuestionCategory, int> correctByCat = {};
      for (final a in attempts) {
        attemptsByCat[a.category] = (attemptsByCat[a.category] ?? 0) + 1;
        if (a.isCorrect) {
          correctByCat[a.category] = (correctByCat[a.category] ?? 0) + 1;
        }
      }

      final Map<QuestionCategory, double> accuracyByCat = {};
      attemptsByCat.forEach((cat, at) {
        final corr = correctByCat[cat] ?? 0;
        accuracyByCat[cat] = at == 0 ? 0.0 : (corr / at) * 100.0;
      });

      final progress = PracticeProgress(
        userId: userId,
        totalAttempts: total,
        correctCount: correct,
        attemptsByCategory: attemptsByCat,
        correctByCategory: correctByCat,
        lastUpdated: attempts.isNotEmpty ? attempts.first.answeredAt : null,
      );

      return Right(progress);
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
