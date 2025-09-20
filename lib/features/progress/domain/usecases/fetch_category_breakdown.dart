import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../repositories/progress_repository.dart';
import '../entities/category_progress.dart';

class FetchCategoryBreakdown {
  final ProgressRepository repository;
  FetchCategoryBreakdown(this.repository);

  Future<Either<Failure, List<CategoryProgress>>> call({
    required String userId,
  }) {
    return repository.getCategoryBreakdown(userId: userId);
  }
}
