import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../mock_exam/domain/entities/question.dart';
import '../repositories/question_bank_repository.dart';

class GetMarkedQuestions {
  final QuestionBankRepository repository;
  GetMarkedQuestions(this.repository);

  Future<Either<Failure, List<Question>>> call({
    required String userId,
    int? limit,
    int? offset,
  }) {
    return repository.getMarkedQuestions(
      userId: userId,
      limit: limit,
      offset: offset,
    );
  }
}
