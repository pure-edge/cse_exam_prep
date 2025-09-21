import '../../domain/entities/exam_submission.dart';
import '../../domain/entities/exam_type.dart';
import '../models/mock_exam_model.dart';
import '../models/exam_result_model.dart';

abstract class MockExamRemoteDataSource {
  /// Fetch a mock exam by type (and optional limit). Throws on failure.
  Future<MockExamModel> fetchMockExam({
    required ExamType type,
    int? numQuestions,
  });

  /// Submit an exam attempt and return computed result.
  Future<ExamResultModel> submitExam(ExamSubmission submission);

  /// Get exam result by attempt id.
  Future<ExamResultModel> getExamResult(String attemptId);

  /// Fetch recent attempts for a user.
  Future<List<ExamResultModel>> fetchUserAttempts({
    required String userId,
    int? limit,
  });
}
