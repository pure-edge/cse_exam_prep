import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart';
import 'package:equatable/equatable.dart';

class PracticeProgress extends Equatable {
  final String userId;
  final int totalAttempts;
  final int correctCount;
  final Map<QuestionCategory, int>? attemptsByCategory;
  final Map<QuestionCategory, int>? correctByCategory;
  final DateTime? lastUpdated;

  const PracticeProgress({
    required this.userId,
    required this.totalAttempts,
    required this.correctCount,
    this.attemptsByCategory,
    this.correctByCategory,
    this.lastUpdated,
  });

  double get overallAccuracy =>
      totalAttempts == 0 ? 0.0 : (correctCount / totalAttempts) * 100.0;

  @override
  List<Object?> get props => [
    userId,
    totalAttempts,
    correctCount,
    attemptsByCategory,
    correctByCategory,
    lastUpdated,
  ];
}
