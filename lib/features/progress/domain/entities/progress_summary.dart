import 'package:equatable/equatable.dart';
import 'category_progress.dart';
import 'performance_entry.dart';
import 'weak_area.dart';

class ProgressSummary extends Equatable {
  final String userId;
  final int totalPracticeAttempts;
  final int totalCorrect;
  final double overallAverageScore; // 0-100
  final List<CategoryProgress>? categoryBreakdown; // optional, premium
  final List<PerformanceEntry>? trend; // optional timeseries
  final List<WeakArea>? weakAreas; // highlighted weak areas

  const ProgressSummary({
    required this.userId,
    required this.totalPracticeAttempts,
    required this.totalCorrect,
    required this.overallAverageScore,
    this.categoryBreakdown,
    this.trend,
    this.weakAreas,
  });

  @override
  List<Object?> get props => [
    userId,
    totalPracticeAttempts,
    totalCorrect,
    overallAverageScore,
    categoryBreakdown,
    trend,
    weakAreas,
  ];
}
