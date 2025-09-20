import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../mock_exam/domain/entities/category.dart';
import '../../../mock_exam/domain/entities/question.dart';
import '../entities/practice_answer.dart';
import '../entities/practice_progress.dart';

abstract class QuestionBankRepository {
  /// Fetch questions for a specific category. Supports paging via limit/offset.
  Future<Either<Failure, List<Question>>> fetchQuestionsByCategory({
    required QuestionCategory category,
    int? limit,
    int? offset,
  });

  /// Fetch a single question by id.
  Future<Either<Failure, Question>> getQuestionById(String questionId);

  /// Validate an answer and persist a practice attempt (sync/cached).
  /// Returns the PracticeAnswer (contains correctness and timestamps).
  Future<Either<Failure, PracticeAnswer>> submitPracticeAnswer({
    required String userId,
    required String questionId,
    required String selectedOptionId,
  });

  /// Mark/unmark a question for review for the current user.
  Future<Either<Failure, void>> markQuestionForReview({
    required String userId,
    required String questionId,
  });

  Future<Either<Failure, void>> unmarkQuestionForReview({
    required String userId,
    required String questionId,
  });

  /// Get list of question ids (or full questions) marked for review by a user.
  Future<Either<Failure, List<Question>>> getMarkedQuestions({
    required String userId,
    int? limit,
    int? offset,
  });

  /// Get aggregated practice progress for a user.
  Future<Either<Failure, PracticeProgress>> getPracticeProgress({
    required String userId,
  });
}
