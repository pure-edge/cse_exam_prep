import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../repositories/question_bank_repository.dart';

class MarkQuestionForReview {
  final QuestionBankRepository repository;
  MarkQuestionForReview(this.repository);

  Future<Either<Failure, void>> call({
    required String userId,
    required String questionId,
  }) {
    return repository.markQuestionForReview(
      userId: userId,
      questionId: questionId,
    );
  }
}

class UnmarkQuestionForReview {
  final QuestionBankRepository repository;
  UnmarkQuestionForReview(this.repository);

  Future<Either<Failure, void>> call({
    required String userId,
    required String questionId,
  }) {
    return repository.unmarkQuestionForReview(
      userId: userId,
      questionId: questionId,
    );
  }
}
