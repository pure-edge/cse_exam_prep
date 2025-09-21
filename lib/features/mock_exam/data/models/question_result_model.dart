import '../../domain/entities/question_result.dart';
import '../../domain/entities/category.dart';

class QuestionResultModel extends QuestionResult {
  const QuestionResultModel({
    required String questionId,
    required String? selectedOptionId,
    required String correctOptionId,
    required bool isCorrect,
    String? explanation,
    required QuestionCategory category,
  }) : super(
         questionId: questionId,
         selectedOptionId: selectedOptionId,
         correctOptionId: correctOptionId,
         isCorrect: isCorrect,
         explanation: explanation,
         category: category,
       );

  factory QuestionResultModel.fromMap(Map<String, dynamic> map) {
    QuestionCategory parseCategory(String? s) {
      switch (s) {
        case 'verbal':
          return QuestionCategory.verbal;
        case 'numerical':
          return QuestionCategory.numerical;
        case 'analytical':
          return QuestionCategory.analytical;
        case 'generalInfo':
        case 'general_info':
        default:
          return QuestionCategory.generalInfo;
      }
    }

    return QuestionResultModel(
      questionId: map['questionId'] as String? ?? '',
      selectedOptionId: map['selectedOptionId'] as String?,
      correctOptionId: map['correctOptionId'] as String? ?? '',
      isCorrect: map['isCorrect'] as bool? ?? false,
      explanation: map['explanation'] as String?,
      category: parseCategory(map['category'] as String?),
    );
  }

  Map<String, dynamic> toMap() => {
    'questionId': questionId,
    'selectedOptionId': selectedOptionId,
    'correctOptionId': correctOptionId,
    'isCorrect': isCorrect,
    'explanation': explanation,
    'category': category.toString().split('.').last,
  };
}
