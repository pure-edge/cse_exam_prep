import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/practice_answer.dart';
import '../repositories/question_bank_repository.dart';

class SubmitPracticeAnswer {
  final QuestionBankRepository repository;
  SubmitPracticeAnswer(this.repository);

  Future<Either<Failure, PracticeAnswer>> call({
    required String userId,
    required String questionId,
    required String selectedOptionId,
  }) {
    return repository.submitPracticeAnswer(
      userId: userId,
      questionId: questionId,
      selectedOptionId: selectedOptionId,
    );
  }
}
