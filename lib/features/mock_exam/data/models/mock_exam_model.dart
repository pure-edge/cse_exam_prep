import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/mock_exam.dart';
import '../../domain/entities/exam_type.dart';
import 'question_model.dart';

class MockExamModel extends MockExam {
  const MockExamModel({
    required String id,
    required ExamType type,
    required int durationMinutes,
    required List<QuestionModel> questions,
    DateTime? createdAt,
  }) : super(
         id: id,
         type: type,
         durationMinutes: durationMinutes,
         questions: questions,
         createdAt: createdAt,
       );

  factory MockExamModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return MockExamModel.fromMap(data, doc.id);
  }

  factory MockExamModel.fromMap(Map<String, dynamic> map, String id) {
    ExamType parseType(String? s) {
      switch (s) {
        case 'professional':
          return ExamType.professional;
        case 'subProfessional':
        case 'sub_professional':
          return ExamType.subProfessional;
        default:
          return ExamType.professional;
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

    List<QuestionModel> questions = [];
    if (map['questions'] is List) {
      questions = (map['questions'] as List)
          .map(
            (e) => QuestionModel.fromMap(
              Map<String, dynamic>.from(e),
              e['id'] as String? ?? '',
            ),
          )
          .toList();
    }

    return MockExamModel(
      id: id,
      type: parseType(map['type'] as String?),
      durationMinutes:
          (map['durationMinutes'] as int?) ?? (map['duration'] as int?) ?? 60,
      questions: questions,
      createdAt: parseTs(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'type': type.toString().split('.').last,
    'durationMinutes': durationMinutes,
    'questions': questions.map((q) => (q as QuestionModel).toMap()).toList(),
    'createdAt': createdAt?.toIso8601String(),
  }..removeWhere((k, v) => v == null);
}
