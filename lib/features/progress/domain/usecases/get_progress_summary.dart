import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/progress_summary.dart';
import '../repositories/progress_repository.dart';

class GetProgressSummary {
  final ProgressRepository repository;
  GetProgressSummary(this.repository);

  Future<Either<Failure, ProgressSummary>> call({
    required String userId,
    bool includeCategoryBreakdown = false,
    bool includeTrend = false,
  }) {
    return repository.getProgressSummary(
      userId: userId,
      includeCategoryBreakdown: includeCategoryBreakdown,
      includeTrend: includeTrend,
    );
  }
}
