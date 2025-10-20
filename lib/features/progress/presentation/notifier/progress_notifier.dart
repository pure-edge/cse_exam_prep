import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/error/failure.dart';
import '../../../mock_exam/domain/entities/category.dart';
import '../../domain/entities/progress_summary.dart';
import '../../domain/entities/category_progress.dart';
import '../../domain/entities/performance_entry.dart';
import '../../domain/entities/weak_area.dart';
import '../../domain/usecases/get_progress_summary.dart';
import '../../domain/usecases/fetch_category_breakdown.dart';
import '../../domain/usecases/fetch_trend.dart';
import '../../domain/usecases/get_weak_areas.dart';
import '../../domain/usecases/fetch_category_history.dart';
import '../state/progress_state.dart';

class ProgressNotifier extends StateNotifier<ProgressState> {
  // All corresponding usecases as attributes (dependency-injected)
  final GetProgressSummary getProgressSummary;
  final FetchCategoryBreakdown fetchCategoryBreakdown;
  final FetchTrend fetchTrend;
  final GetWeakAreas getWeakAreas;
  final FetchCategoryHistory fetchCategoryHistory;

  ProgressNotifier({
    required this.getProgressSummary,
    required this.fetchCategoryBreakdown,
    required this.fetchTrend,
    required this.getWeakAreas,
    required this.fetchCategoryHistory,
  }) : super(const ProgressState());

  Future<void> loadSummary({
    required String userId,
    bool includeCategoryBreakdown = false,
    bool includeTrend = false,
  }) async {
    state = state.copyWith(
      status: ProgressStatus.loadingSummary,
      errorMessage: null,
    );
    final Either<Failure, ProgressSummary> res = await getProgressSummary(
      userId: userId,
      includeCategoryBreakdown: includeCategoryBreakdown,
      includeTrend: includeTrend,
    );
    res.fold(
      (f) => state = state.copyWith(
        status: ProgressStatus.error,
        errorMessage: f.message,
      ),
      (s) => state = state.copyWith(
        status: ProgressStatus.loadedSummary,
        summary: s,
      ),
    );
  }

  Future<void> loadCategoryBreakdown({required String userId}) async {
    state = state.copyWith(
      status: ProgressStatus.loadingCategoryBreakdown,
      errorMessage: null,
    );
    final Either<Failure, List<CategoryProgress>> res =
        await fetchCategoryBreakdown(userId: userId);
    res.fold(
      (f) => state = state.copyWith(
        status: ProgressStatus.error,
        errorMessage: f.message,
      ),
      (list) => state = state.copyWith(
        status: ProgressStatus.loadedCategoryBreakdown,
        categoryBreakdown: list,
      ),
    );
  }

  Future<void> loadTrend({
    required String userId,
    DateTime? from,
    DateTime? to,
  }) async {
    state = state.copyWith(
      status: ProgressStatus.loadingTrend,
      errorMessage: null,
    );
    final Either<Failure, List<PerformanceEntry>> res = await fetchTrend(
      userId: userId,
      from: from,
      to: to,
    );
    res.fold(
      (f) => state = state.copyWith(
        status: ProgressStatus.error,
        errorMessage: f.message,
      ),
      (list) => state = state.copyWith(
        status: ProgressStatus.loadedTrend,
        trend: list,
      ),
    );
  }

  Future<void> loadWeakAreas({required String userId, int? limit}) async {
    state = state.copyWith(
      status: ProgressStatus.loadingWeakAreas,
      errorMessage: null,
    );
    final Either<Failure, List<WeakArea>> res = await getWeakAreas(
      userId: userId,
      limit: limit,
    );
    res.fold(
      (f) => state = state.copyWith(
        status: ProgressStatus.error,
        errorMessage: f.message,
      ),
      (list) => state = state.copyWith(
        status: ProgressStatus.loadedWeakAreas,
        weakAreas: list,
      ),
    );
  }

  Future<void> loadCategoryHistory({
    required String userId,
    required QuestionCategory category,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    state = state.copyWith(
      status: ProgressStatus.loadingCategoryHistory,
      errorMessage: null,
    );
    final Either<Failure, List<PerformanceEntry>> res =
        await fetchCategoryHistory(
          userId: userId,
          category: category,
          from: from,
          to: to,
          limit: limit,
        );
    res.fold(
      (f) => state = state.copyWith(
        status: ProgressStatus.error,
        errorMessage: f.message,
      ),
      (list) => state = state.copyWith(
        status: ProgressStatus.loadedCategoryHistory,
        categoryHistory: list,
      ),
    );
  }
}
