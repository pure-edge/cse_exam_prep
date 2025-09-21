import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/exam_result.dart';
import 'question_result_model.dart';
import '../../domain/entities/category.dart';

class ExamResultModel extends ExamResult {
  const ExamResultModel({
    required String attemptId,
    required String mockExamId,
    required String userId,
    required int totalQuestions,
    required int correctCount,
    required double overallScore,
    Map<QuestionCategory, double>? scoreByCategory,
    required List<QuestionResultModel> questionResults,
    required Duration durationTaken,
    required DateTime completedAt,
  }) : super(
         attemptId: attemptId,
         mockExamId: mockExamId,
         userId: userId,
         totalQuestions: totalQuestions,
         correctCount: correctCount,
         overallScore: overallScore,
         scoreByCategory: scoreByCategory,
         questionResults: questionResults,
         durationTaken: durationTaken,
         completedAt: completedAt,
       );

  factory ExamResultModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ExamResultModel.fromMap(data, doc.id);
  }

  factory ExamResultModel.fromMap(Map<String, dynamic> map, String id) {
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

    Map<QuestionCategory, double>? scoreByCat;
    if (map['scoreByCategory'] is Map) {
      scoreByCat = {};
      (map['scoreByCategory'] as Map).forEach((k, v) {
        final cat = parseCategory(k.toString());
        scoreByCat![cat] = (v as num).toDouble();
      });
    }

    List<QuestionResultModel> qResults = [];
    if (map['questionResults'] is List) {
      qResults = (map['questionResults'] as List)
          .map((e) => QuestionResultModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    }

    final durationSeconds =
        (map['durationTakenSeconds'] as int?) ??
        (map['durationTaken'] as int?) ??
        0;

    return ExamResultModel(
      attemptId: id,
      mockExamId: map['mockExamId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      totalQuestions: map['totalQuestions'] as int? ?? qResults.length,
      correctCount:
          map['correctCount'] as int? ??
          qResults.where((r) => r.isCorrect).length,
      overallScore: (map['overallScore'] as num?)?.toDouble() ?? 0.0,
      scoreByCategory: scoreByCat,
      questionResults: qResults,
      durationTaken: Duration(seconds: durationSeconds),
      completedAt: map['completedAt'] is Timestamp
          ? (map['completedAt'] as Timestamp).toDate()
          : DateTime.parse(map['completedAt'].toString()),
    );
  }

  Map<String, dynamic> toMap() => {
    'mockExamId': mockExamId,
    'userId': userId,
    'totalQuestions': totalQuestions,
    'correctCount': correctCount,
    'overallScore': overallScore,
    'scoreByCategory': scoreByCategory?.map(
      (k, v) => MapEntry(k.toString().split('.').last, v),
    ),
    'questionResults': questionResults
        .map((q) => (q as QuestionResultModel).toMap())
        .toList(),
    'durationTakenSeconds': durationTaken.inSeconds,
    'completedAt': Timestamp.fromDate(completedAt),
  }..removeWhere((k, v) => v == null);
}
