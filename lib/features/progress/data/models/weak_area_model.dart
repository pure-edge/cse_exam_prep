import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart';

import '../../domain/entities/weak_area.dart';

class WeakAreaModel extends WeakArea {
  const WeakAreaModel({
    required QuestionCategory category,
    required double accuracy,
    required int attempts,
    String? note,
  }) : super(
         category: category,
         accuracy: accuracy,
         attempts: attempts,
         note: note,
       );

  factory WeakAreaModel.fromMap(Map<String, dynamic> map) {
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

    return WeakAreaModel(
      category: parseCategory(map['category'] as String?),
      accuracy: (map['accuracy'] as num?)?.toDouble() ?? 0.0,
      attempts: (map['attempts'] as num?)?.toInt() ?? 0,
      note: map['note'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'category': category.toString().split('.').last,
    'accuracy': accuracy,
    'attempts': attempts,
    if (note != null) 'note': note,
  };
}
