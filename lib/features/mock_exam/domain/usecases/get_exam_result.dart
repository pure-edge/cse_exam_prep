import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/exam_result.dart';
import '../repositories/mock_exam_repository.dart';

class GetExamResult {
  final MockExamRepository repository;
  GetExamResult(this.repository);

  Future<Either<Failure, ExamResult>> call(String attemptId) {
    return repository.getExamResult(attemptId);
  }
}
