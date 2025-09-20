import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../mock_exam/domain/entities/category.dart';
import '../../../mock_exam/domain/entities/question.dart';
import '../repositories/question_bank_repository.dart';

class FetchQuestionsByCategory {
  final QuestionBankRepository repository;
  FetchQuestionsByCategory(this.repository);

  Future<Either<Failure, List<Question>>> call({
    required QuestionCategory category,
    int? limit,
    int? offset,
  }) {
    return repository.fetchQuestionsByCategory(
      category: category,
      limit: limit,
      offset: offset,
    );
  }
}
