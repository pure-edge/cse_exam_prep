import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart';
import 'package:equatable/equatable.dart';

class PracticeAnswer extends Equatable {
  final String questionId;
  final String selectedOptionId;
  final String correctOptionId;
  final bool isCorrect;
  final DateTime answeredAt;
  final QuestionCategory category;

  const PracticeAnswer({
    required this.questionId,
    required this.selectedOptionId,
    required this.correctOptionId,
    required this.isCorrect,
    required this.answeredAt,
    required this.category,
  });

  @override
  List<Object?> get props => [
    questionId,
    selectedOptionId,
    correctOptionId,
    isCorrect,
    answeredAt,
    category,
  ];
}
