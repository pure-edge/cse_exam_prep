import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../entities/progress_summary.dart';
import '../entities/category_progress.dart';
import '../entities/performance_entry.dart';
import '../entities/weak_area.dart';

abstract class ProgressRepository {
  /// Get a summary of progress for dashboard (optionally include category breakdown/trend).
  Future<Either<Failure, ProgressSummary>> getProgressSummary({
    required String userId,
    bool includeCategoryBreakdown = false,
    bool includeTrend = false,
  });

  /// Get per-category breakdown (detailed). Useful for premium view.
  Future<Either<Failure, List<CategoryProgress>>> getCategoryBreakdown({
    required String userId,
  });

  /// Get timeseries/trend data (score points) for charting.
  Future<Either<Failure, List<PerformanceEntry>>> fetchTrend({
    required String userId,
    DateTime? from,
    DateTime? to,
  });

  /// Return weak areas (categories with lowest accuracy), ordered ascending by accuracy.
  Future<Either<Failure, List<WeakArea>>> getWeakAreas({
    required String userId,
    int? limit,
  });

  /// Fetch historical performance entries for a specific category (detailed history).
  Future<Either<Failure, List<PerformanceEntry>>> fetchCategoryHistory({
    required String userId,
    required QuestionCategory category,
    DateTime? from,
    DateTime? to,
    int? limit,
  });
}
