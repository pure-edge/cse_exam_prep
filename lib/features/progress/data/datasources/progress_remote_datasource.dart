import '../models/progress_summary_model.dart';
import '../models/category_progress_model.dart';
import '../models/performance_entry_model.dart';
import '../models/weak_area_model.dart';

abstract class ProgressRemoteDataSource {
  Future<ProgressSummaryModel> getProgressSummary({
    required String userId,
    bool includeCategoryBreakdown = false,
    bool includeTrend = false,
  });

  Future<List<CategoryProgressModel>> getCategoryBreakdown({
    required String userId,
  });

  Future<List<PerformanceEntryModel>> fetchTrend({
    required String userId,
    DateTime? from,
    DateTime? to,
  });

  Future<List<WeakAreaModel>> getWeakAreas({
    required String userId,
    int? limit,
  });

  Future<List<PerformanceEntryModel>> fetchCategoryHistory({
    required String userId,
    required String category, // category as string key
    DateTime? from,
    DateTime? to,
    int? limit,
  });
}