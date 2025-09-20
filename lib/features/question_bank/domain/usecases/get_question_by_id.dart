import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../mock_exam/domain/entities/question.dart';
import '../repositories/question_bank_repository.dart';

class GetQuestionById {
  final QuestionBankRepository repository;
  GetQuestionById(this.repository);

  Future<Either<Failure, Question>> call(String questionId) {
    return repository.getQuestionById(questionId);
  }
}
