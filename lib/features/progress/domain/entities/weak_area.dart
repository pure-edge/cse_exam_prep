import 'package:equatable/equatable.dart';
import '../../../mock_exam/domain/entities/category.dart';

class WeakArea extends Equatable {
  final QuestionCategory category;
  final double accuracy; // 0-100
  final int attempts;
  final String? note; // optional suggestion or description

  const WeakArea({
    required this.category,
    required this.accuracy,
    required this.attempts,
    this.note,
  });

  @override
  List<Object?> get props => [category, accuracy, attempts, note];
}
