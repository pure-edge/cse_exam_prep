import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/exam_submission.dart';
import '../../domain/entities/exam_type.dart';
import 'mock_exam_remote_datasource.dart';
import '../models/mock_exam_model.dart';
import '../models/exam_submission_model.dart';
import '../models/exam_result_model.dart';
import '../models/question_model.dart';
import '../models/question_result_model.dart';

class MockExamRemoteDataSourceFirebase implements MockExamRemoteDataSource {
  final FirebaseFirestore _firestore;
  final String examsCollection;
  final String resultsCollection;

  MockExamRemoteDataSourceFirebase({
    FirebaseFirestore? firestore,
    this.examsCollection = 'mock_exams',
    this.resultsCollection = 'exam_results',
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  String _typeToString(ExamType t) {
    switch (t) {
      case ExamType.subProfessional:
        return 'subProfessional';
      case ExamType.professional:
        return 'professional';
    }
  }

  @override
  Future<MockExamModel> fetchMockExam({
    required ExamType type,
    int? numQuestions,
  }) async {
    final typeStr = _typeToString(type);
    final q = await _firestore
        .collection(examsCollection)
        .where('type', isEqualTo: typeStr)
        .limit(1)
        .get();

    if (q.docs.isEmpty) {
      throw Exception('No mock exam found for type $typeStr');
    }

    final doc = q.docs.first;
    // try to build questions either from embedded array or from subcollection 'questions'
    final data = doc.data();
    List<QuestionModel> questions = [];

    if (data['questions'] is List && (data['questions'] as List).isNotEmpty) {
      questions = (data['questions'] as List)
          .map(
            (e) => QuestionModel.fromMap(
              Map<String, dynamic>.from(e),
              e['id'] as String? ?? '',
            ),
          )
          .toList();
    } else {
      // fetch questions subcollection
      final qdocs = await doc.reference.collection('questions').get();
      questions = qdocs.docs
          .map((d) => QuestionModel.fromMap(d.data(), d.id))
          .toList();
    }

    if (numQuestions != null && questions.length > numQuestions) {
      questions = questions.sublist(0, numQuestions);
    }

    return MockExamModel(
      id: doc.id,
      type: data['type'] == 'professional'
          ? ExamType.professional
          : ExamType.subProfessional,
      durationMinutes: (data['durationMinutes'] as int?) ?? 60,
      questions: questions,
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  @override
  Future<ExamResultModel> submitExam(ExamSubmission submission) async {
    // convert domain ExamSubmission to ExamSubmissionModel
    final ExamSubmissionModel subModel = ExamSubmissionModel(
      answers: submission.answers,
      mockExamId: submission.mockExamId,
      userId: submission.userId,
      startedAt: submission.startedAt,
      submittedAt: submission.submittedAt,
    );

    // fetch exam to get correct answers
    final examDoc = await _firestore
        .collection(examsCollection)
        .doc(subModel.mockExamId)
        .get();
    if (!examDoc.exists)
      throw Exception('Mock exam not found: ${subModel.mockExamId}');

    final examModel = MockExamModel.fromDoc(examDoc);
    final questions = examModel.questions;

    // compute per-question results
    final List<QuestionResultModel> qResults = [];
    final Map<QuestionCategory, int> totalByCat = {};
    final Map<QuestionCategory, int> correctByCat = {};

    for (final q in questions) {
      final selected = subModel.answers[q.id];
      final isCorrect = selected != null && selected == q.correctOptionId;
      qResults.add(
        QuestionResultModel(
          questionId: q.id,
          selectedOptionId: selected,
          correctOptionId: q.correctOptionId,
          isCorrect: isCorrect,
          explanation: q.explanation,
          category: q.category,
        ),
      );

      totalByCat[q.category] = (totalByCat[q.category] ?? 0) + 1;
      if (isCorrect)
        correctByCat[q.category] = (correctByCat[q.category] ?? 0) + 1;
    }

    final totalQ = questions.length;
    final correctCount = qResults.where((r) => r.isCorrect).length;
    final overallScore = totalQ == 0 ? 0.0 : (correctCount / totalQ) * 100.0;

    final Map<String, double> scoreByCategoryForStore = {};
    final Map<QuestionCategory, double> scoreByCategory = {};
    totalByCat.forEach((cat, total) {
      final correct = correctByCat[cat] ?? 0;
      final pct = total == 0 ? 0.0 : (correct / total) * 100.0;
      scoreByCategory[cat] = pct;
      scoreByCategoryForStore[cat.toString().split('.').last] = pct;
    });

    final durationSeconds = subModel.submittedAt
        .difference(subModel.startedAt)
        .inSeconds;
    final now = DateTime.now();

    final resultMap = {
      'mockExamId': subModel.mockExamId,
      'userId': subModel.userId,
      'totalQuestions': totalQ,
      'correctCount': correctCount,
      'overallScore': overallScore,
      'scoreByCategory': scoreByCategoryForStore,
      'questionResults': qResults.map((q) => q.toMap()).toList(),
      'durationTakenSeconds': durationSeconds,
      'completedAt': Timestamp.fromDate(subModel.submittedAt),
      'createdAt': Timestamp.fromDate(now),
    };

    final docRef = await _firestore
        .collection(resultsCollection)
        .add(resultMap);
    final storedDoc = await docRef.get();

    return ExamResultModel.fromDoc(storedDoc);
  }

  @override
  Future<ExamResultModel> getExamResult(String attemptId) async {
    final doc = await _firestore
        .collection(resultsCollection)
        .doc(attemptId)
        .get();
    if (!doc.exists) throw Exception('Attempt not found: $attemptId');
    return ExamResultModel.fromDoc(doc);
  }

  @override
  Future<List<ExamResultModel>> fetchUserAttempts({
    required String userId,
    int? limit,
  }) async {
    Query q = _firestore
        .collection(resultsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('completedAt', descending: true);
    if (limit != null) q = q.limit(limit);
    final snap = await q.get();
    return snap.docs.map((d) => ExamResultModel.fromDoc(d)).toList();
  }
}
