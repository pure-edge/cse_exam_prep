import 'package:equatable/equatable.dart';
import 'category.dart';

class QuestionResult extends Equatable {
  final String questionId;
  final String? selectedOptionId;
  final String correctOptionId;
  final bool isCorrect;
  final String? explanation;
  final QuestionCategory category;

  const QuestionResult({
    required this.questionId,
    required this.selectedOptionId,
    required this.correctOptionId,
    required this.isCorrect,
    this.explanation,
    required this.category,
  });

  @override
  List<Object?> get props => [
    questionId,
    selectedOptionId,
    correctOptionId,
    isCorrect,
    explanation,
    category,
  ];
}
