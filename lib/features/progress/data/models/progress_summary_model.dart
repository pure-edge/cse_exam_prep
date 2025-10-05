import '../../domain/entities/progress_summary.dart';
import 'category_progress_model.dart';
import 'performance_entry_model.dart';
import 'weak_area_model.dart';

class ProgressSummaryModel extends ProgressSummary {
  const ProgressSummaryModel({
    required String userId,
    required int totalPracticeAttempts,
    required int totalCorrect,
    required double overallAverageScore,
    List<CategoryProgressModel>? categoryBreakdown,
    List<PerformanceEntryModel>? trend,
    List<WeakAreaModel>? weakAreas,
  }) : super(
         userId: userId,
         totalPracticeAttempts: totalPracticeAttempts,
         totalCorrect: totalCorrect,
         overallAverageScore: overallAverageScore,
         categoryBreakdown: categoryBreakdown,
         trend: trend,
         weakAreas: weakAreas,
       );

  factory ProgressSummaryModel.fromMap(Map<String, dynamic> map) {
    List<CategoryProgressModel>? cats;
    if (map['categoryBreakdown'] is List) {
      cats = (map['categoryBreakdown'] as List)
          .map(
            (e) => CategoryProgressModel.fromMap(Map<String, dynamic>.from(e)),
          )
          .toList();
    }

    List<PerformanceEntryModel>? trend;
    if (map['trend'] is List) {
      trend = (map['trend'] as List)
          .map(
            (e) => PerformanceEntryModel.fromMap(Map<String, dynamic>.from(e)),
          )
          .toList();
    }

    List<WeakAreaModel>? weak;
    if (map['weakAreas'] is List) {
      weak = (map['weakAreas'] as List)
          .map((e) => WeakAreaModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    }

    return ProgressSummaryModel(
      userId: map['userId'] as String? ?? '',
      totalPracticeAttempts:
          (map['totalPracticeAttempts'] as num?)?.toInt() ?? 0,
      totalCorrect: (map['totalCorrect'] as num?)?.toInt() ?? 0,
      overallAverageScore:
          (map['overallAverageScore'] as num?)?.toDouble() ?? 0.0,
      categoryBreakdown: cats,
      trend: trend,
      weakAreas: weak,
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'totalPracticeAttempts': totalPracticeAttempts,
    'totalCorrect': totalCorrect,
    'overallAverageScore': overallAverageScore,
    'categoryBreakdown': categoryBreakdown
        ?.map((c) => (c as CategoryProgressModel).toMap())
        .toList(),
    'trend': trend?.map((t) => (t as PerformanceEntryModel).toMap()).toList(),
    'weakAreas': weakAreas?.map((w) => (w as WeakAreaModel).toMap()).toList(),
  }..removeWhere((k, v) => v == null);
}
