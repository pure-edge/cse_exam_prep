import 'package:equatable/equatable.dart';
import '../../domain/entities/progress_summary.dart';
import '../../domain/entities/category_progress.dart';
import '../../domain/entities/performance_entry.dart';
import '../../domain/entities/weak_area.dart';

enum ProgressStatus {
  initial,
  loadingSummary,
  loadedSummary,
  loadingCategoryBreakdown,
  loadedCategoryBreakdown,
  loadingTrend,
  loadedTrend,
  loadingWeakAreas,
  loadedWeakAreas,
  loadingCategoryHistory,
  loadedCategoryHistory,
  error,
}

class ProgressState extends Equatable {
  final ProgressStatus status;
  final ProgressSummary? summary;
  final List<CategoryProgress>? categoryBreakdown;
  final List<PerformanceEntry>? trend;
  final List<WeakArea>? weakAreas;
  final List<PerformanceEntry>? categoryHistory;
  final String? errorMessage;

  const ProgressState({
    this.status = ProgressStatus.initial,
    this.summary,
    this.categoryBreakdown,
    this.trend,
    this.weakAreas,
    this.categoryHistory,
    this.errorMessage,
  });

  ProgressState copyWith({
    ProgressStatus? status,
    ProgressSummary? summary,
    List<CategoryProgress>? categoryBreakdown,
    List<PerformanceEntry>? trend,
    List<WeakArea>? weakAreas,
    List<PerformanceEntry>? categoryHistory,
    String? errorMessage,
  }) {
    return ProgressState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      categoryBreakdown: categoryBreakdown ?? this.categoryBreakdown,
      trend: trend ?? this.trend,
      weakAreas: weakAreas ?? this.weakAreas,
      categoryHistory: categoryHistory ?? this.categoryHistory,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    summary,
    categoryBreakdown,
    trend,
    weakAreas,
    categoryHistory,
    errorMessage,
  ];
}
