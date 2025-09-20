import 'package:equatable/equatable.dart';
import 'question_result.dart';
import 'category.dart';

class ExamResult extends Equatable {
  final String attemptId;
  final String mockExamId;
  final String userId;
  final int totalQuestions;
  final int correctCount;
  final double overallScore; // percentage 0-100
  final Map<QuestionCategory, double>? scoreByCategory; // percentage per category
  final List<QuestionResult> questionResults;
  final Duration durationTaken;
  final DateTime completedAt;

  const ExamResult({
    required this.attemptId,
    required this.mockExamId,
    required this.userId,
    required this.totalQuestions,
    required this.correctCount,
    required this.overallScore,
    this.scoreByCategory,
    required this.questionResults,
    required this.durationTaken,
    required this.completedAt,
  });

  @override
  List<Object?> get props => [
        attemptId,
        mockExamId,
        userId,
        totalQuestions,
        correctCount,
        overallScore,
        // Note: Maps compare by reference; if you need deep equality consider
        // converting to an ordered List or using a custom equality.
        scoreByCategory,
        questionResults,
        durationTaken,
        completedAt,
      ];
}