import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/weak_area.dart';
import '../repositories/progress_repository.dart';

class GetWeakAreas {
  final ProgressRepository repository;
  GetWeakAreas(this.repository);

  Future<Either<Failure, List<WeakArea>>> call({
    required String userId,
    int? limit,
  }) {
    return repository.getWeakAreas(userId: userId, limit: limit);
  }
}
