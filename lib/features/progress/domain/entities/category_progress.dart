import 'package:equatable/equatable.dart';
import '../../../mock_exam/domain/entities/category.dart';

class CategoryProgress extends Equatable {
  final QuestionCategory category;
  final int attempts;
  final int correct;
  final double accuracy; // 0-100
  final double averageScore; // 0-100

  const CategoryProgress({
    required this.category,
    required this.attempts,
    required this.correct,
    required this.accuracy,
    required this.averageScore,
  });

  @override
  List<Object?> get props => [
    category,
    attempts,
    correct,
    accuracy,
    averageScore,
  ];
}
