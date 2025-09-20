import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../repositories/progress_repository.dart';
import '../entities/performance_entry.dart';

class FetchTrend {
  final ProgressRepository repository;
  FetchTrend(this.repository);

  Future<Either<Failure, List<PerformanceEntry>>> call({
    required String userId,
    DateTime? from,
    DateTime? to,
  }) {
    return repository.fetchTrend(userId: userId, from: from, to: to);
  }
}
