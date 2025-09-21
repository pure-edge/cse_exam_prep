import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/practice_progress.dart';
import '../../../mock_exam/domain/entities/category.dart';

class PracticeProgressModel extends PracticeProgress {
  const PracticeProgressModel({
    required super.userId,
    required super.totalAttempts,
    required super.correctCount,
    super.attemptsByCategory,
    super.correctByCategory,
    super.lastUpdated,
  });

  factory PracticeProgressModel.fromMap(Map<String, dynamic> map) {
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

    Map<QuestionCategory, int> attemptsByCat = {};
    if (map['attemptsByCategory'] is Map) {
      (map['attemptsByCategory'] as Map).forEach((k, v) {
        attemptsByCat[parseCategory(k.toString())] = (v as num).toInt();
      });
    }

    Map<QuestionCategory, int> correctByCat = {};
    if (map['correctByCategory'] is Map) {
      (map['correctByCategory'] as Map).forEach((k, v) {
        correctByCat[parseCategory(k.toString())] = (v as num).toInt();
      });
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

    return PracticeProgressModel(
      userId: map['userId'] as String? ?? '',
      totalAttempts: (map['totalAttempts'] as int?) ?? 0,
      correctCount: (map['correctCount'] as int?) ?? 0,
      attemptsByCategory: attemptsByCat,
      correctByCategory: correctByCat,
      lastUpdated: parseTs(map['lastUpdated']),
    );
  }

  Map<String, dynamic> toMap() {
    String catToString(QuestionCategory c) => c.toString().split('.').last;
    return {
      'userId': userId,
      'totalAttempts': totalAttempts,
      'correctCount': correctCount,
      'attemptsByCategory': attemptsByCategory?.map(
        (k, v) => MapEntry(catToString(k), v),
      ),
      'correctByCategory': correctByCategory?.map(
        (k, v) => MapEntry(catToString(k), v),
      ),
      'lastUpdated': lastUpdated != null
          ? Timestamp.fromDate(lastUpdated!)
          : null,
    }..removeWhere((k, v) => v == null);
  }
}
