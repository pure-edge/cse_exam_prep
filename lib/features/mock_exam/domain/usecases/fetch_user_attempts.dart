import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/exam_result.dart';
import '../repositories/mock_exam_repository.dart';

class FetchUserAttempts {
  final MockExamRepository repository;

  FetchUserAttempts(this.repository);

  Future<Either<Failure, List<ExamResult>>> call({
    required String userId,
    int? limit,
  }) {
    return repository.fetchUserAttempts(userId: userId, limit: limit);
  }
}
