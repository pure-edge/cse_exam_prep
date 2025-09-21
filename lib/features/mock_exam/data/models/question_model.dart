import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/question.dart';
import 'option_model.dart';
import '../../domain/entities/category.dart';

class QuestionModel extends Question {
  const QuestionModel({
    required String id,
    required String text,
    required List<OptionModel> options,
    required String correctOptionId,
    String? explanation,
    required QuestionCategory category,
    int? difficulty,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super(
         id: id,
         text: text,
         options: options,
         correctOptionId: correctOptionId,
         explanation: explanation,
         category: category,
         difficulty: difficulty,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  factory QuestionModel.fromMap(Map<String, dynamic> map, String id) {
    List<OptionModel> options = [];
    if (map['options'] is List) {
      options = (map['options'] as List)
          .map((e) => OptionModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();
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
        case 'general_info':
        case 'generalinfo':
          return QuestionCategory.generalInfo;
        default:
          return QuestionCategory.generalInfo;
      }
    }

    DateTime? parseTs(dynamic v) {
      if (v == null) return null;
      if (v is Timestamp) return v.toDate();
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return null;
      }
    }

    return QuestionModel(
      id: id,
      text: map['text'] as String? ?? '',
      options: options,
      correctOptionId: map['correctOptionId'] as String? ?? '',
      explanation: map['explanation'] as String?,
      category: parseCategory(map['category'] as String?),
      difficulty: map['difficulty'] as int?,
      createdAt: parseTs(map['createdAt']),
      updatedAt: parseTs(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'text': text,
    'options': options.map((o) => (o as OptionModel).toMap()).toList(),
    'correctOptionId': correctOptionId,
    'explanation': explanation,
    'category': category.toString().split('.').last,
    'difficulty': difficulty,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  }..removeWhere((k, v) => v == null);
}
