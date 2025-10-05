import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../mock_exam/domain/entities/category.dart';
import '../../domain/entities/practice_answer.dart';

class PracticeAnswerModel extends PracticeAnswer {
  const PracticeAnswerModel({
    required super.questionId,
    required super.selectedOptionId,
    required super.correctOptionId,
    required super.isCorrect,
    required super.answeredAt,
    required super.category,
  });

  // convert a Map to PracticeAnswerModel
  factory PracticeAnswerModel.fromMap(Map<String, dynamic> map) {
    DateTime parseTs(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is Timestamp) return v.toDate();
      return DateTime.parse(v.toString());
    }

    QuestionCategory parseCategory(String? s) {
      switch (s) {
        case 'verbal':
          return QuestionCategory.verbal;
        case 'numerical':
          return QuestionCategory.numerical;
        case 'analytical':
          return QuestionCategory.analytical;
        case 'generalInfo':
        default:
          return QuestionCategory.generalInfo;
      }
    }

    return PracticeAnswerModel(
      questionId: map['questionId'] as String? ?? '',
      selectedOptionId: map['selectedOptionId'] as String? ?? '',
      correctOptionId: map['correctOptionId'] as String? ?? '',
      isCorrect: map['isCorrect'] as bool? ?? false,
      answeredAt: parseTs(map['answeredAt']),
      category: parseCategory(map['category'] as String?),
    );
  }

  // convert PracticeAnswerModel to Map
  Map<String, dynamic> toMap() => {
    'questionId': questionId,
    'selectedOptionId': selectedOptionId,
    'correctOptionId': correctOptionId,
    'isCorrect': isCorrect,
    'answeredAt': Timestamp.fromDate(answeredAt),
    'category': category.toString().split('.').last,
  };
}
