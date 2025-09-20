import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/practice_progress.dart';
import '../repositories/question_bank_repository.dart';

class GetPracticeProgress {
  final QuestionBankRepository repository;
  GetPracticeProgress(this.repository);

  Future<Either<Failure, PracticeProgress>> call({required String userId}) {
    return repository.getPracticeProgress(userId: userId);
  }
}
