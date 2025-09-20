import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/exam_result.dart';
import '../entities/exam_submission.dart';
import '../repositories/mock_exam_repository.dart';

class SubmitExam {
  final MockExamRepository repository;
  SubmitExam(this.repository);

  Future<Either<Failure, ExamResult>> call(ExamSubmission submission) {
    return repository.submitExam(submission);
  }
}
