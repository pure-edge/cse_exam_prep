import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/mock_exam.dart';
import '../entities/exam_type.dart';
import '../repositories/mock_exam_repository.dart';

class FetchMockExam {
  final MockExamRepository repository;

  FetchMockExam(this.repository); // constructor

  Future<Either<Failure, MockExam>> call({
    required ExamType type,
    int? numQuestions, // optional parameter
  }) {
    return repository.fetchMockExam(type: type, numQuestions: numQuestions);
  }
}
