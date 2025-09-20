import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../mock_exam/domain/entities/category.dart';
import '../repositories/progress_repository.dart';
import '../entities/performance_entry.dart';

class FetchCategoryHistory {
  final ProgressRepository repository;
  FetchCategoryHistory(this.repository);

  Future<Either<Failure, List<PerformanceEntry>>> call({
    required String userId,
    required QuestionCategory category,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) {
    return repository.fetchCategoryHistory(
      userId: userId,
      category: category,
      from: from,
      to: to,
      limit: limit,
    );
  }
}
