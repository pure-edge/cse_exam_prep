import '../../domain/entities/exam_submission.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ExamSubmissionModel extends ExamSubmission {
  const ExamSubmissionModel({
    required Map<String, String> answers,
    required String mockExamId,
    required String userId,
    required DateTime startedAt,
    required DateTime submittedAt,
  }) : super(
         answers: answers,
         mockExamId: mockExamId,
         userId: userId,
         startedAt: startedAt,
         submittedAt: submittedAt,
       );

  factory ExamSubmissionModel.fromMap(Map<String, dynamic> map) {
    final answersMap = <String, String>{};
    if (map['answers'] is Map) {
      (map['answers'] as Map).forEach((k, v) {
        answersMap[k.toString()] = v.toString();
      });
    }
    DateTime parseTs(dynamic v) {
      if (v is Timestamp) return v.toDate();
      return DateTime.parse(v.toString());
    }

    return ExamSubmissionModel(
      answers: answersMap,
      mockExamId: map['mockExamId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      startedAt: parseTs(map['startedAt']),
      submittedAt: parseTs(map['submittedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'answers': answers,
    'mockExamId': mockExamId,
    'userId': userId,
    'startedAt': Timestamp.fromDate(startedAt),
    'submittedAt': Timestamp.fromDate(submittedAt),
  };
}
