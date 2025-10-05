import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart';

import '../../domain/entities/category_progress.dart';

class CategoryProgressModel extends CategoryProgress {
  const CategoryProgressModel({
    required super.category,
    required super.attempts,
    required super.correct,
    required super.accuracy,
    required super.averageScore,
  });

  factory CategoryProgressModel.fromMap(Map<String, dynamic> map) {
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

    return CategoryProgressModel(
      category: parseCategory(map['category'] as String?),
      attempts: (map['attempts'] as num?)?.toInt() ?? 0,
      correct: (map['correct'] as num?)?.toInt() ?? 0,
      accuracy: (map['accuracy'] as num?)?.toDouble() ?? 0.0,
      averageScore: (map['averageScore'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() => {
    'category': category.toString().split('.').last,
    'attempts': attempts,
    'correct': correct,
    'accuracy': accuracy,
    'averageScore': averageScore,
  };
}
