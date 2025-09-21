import '../../../mock_exam/data/models/question_model.dart';
import '../../../mock_exam/domain/entities/category.dart';
import '../models/practice_answer_model.dart';
import '../models/practice_progress_model.dart';

abstract class QuestionBankRemoteDataSource {
  /// Fetch questions for a category (optionally paginated).
  Future<List<QuestionModel>> fetchQuestionsByCategory({
    required QuestionCategory category,
    int? limit,
    int? offset,
  });

  /// Fetch single question by id.
  Future<QuestionModel> getQuestionById(String questionId);

  /// Submit a practice answer and persist it. Returns the persisted attempt.
  Future<PracticeAnswerModel> submitPracticeAnswer({
    required String userId,
    required String questionId,
    required String selectedOptionId,
  });

  /// Mark question for review for a user.
  Future<void> markQuestionForReview({
    required String userId,
    required String questionId,
  });

  /// Unmark question for review for a user.
  Future<void> unmarkQuestionForReview({
    required String userId,
    required String questionId,
  });

  /// Get marked questions for a user.
  Future<List<QuestionModel>> getMarkedQuestions({
    required String userId,
    int? limit,
    int? offset,
  });

  /// Get aggregated practice progress for a user.
  Future<PracticeProgressModel> getPracticeProgress({required String userId});

  // Backwards-compatible helper (optional). Implementations may still provide it.
  Future<List<PracticeAnswerModel>> fetchPracticeAttempts({
    required String userId,
    int? limit,
  });
}
