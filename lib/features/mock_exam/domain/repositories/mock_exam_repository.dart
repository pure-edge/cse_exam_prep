import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/exam_result.dart';
import '../entities/exam_submission.dart';
import '../entities/mock_exam.dart';
import '../entities/exam_type.dart';

abstract class MockExamRepository {
  // list of CRUD operations
  /// Fetch a mock exam for given type. [numQuestions] optional hint.
  Future<Either<Failure, MockExam>> fetchMockExam({
    required ExamType type,
    int? numQuestions,
  });

  /// Submit an exam attempt and receive the computed result/analysis.
  Future<Either<Failure, ExamResult>> submitExam(ExamSubmission submission);

  /// Get a previously computed result for review (by attempt id).
  Future<Either<Failure, ExamResult>> getExamResult(String attemptId);

  /// Optionally fetch recent attempts for a user (for history / retry).
  Future<Either<Failure, List<ExamResult>>> fetchUserAttempts({
    required String userId,
    int? limit,
  });
}
