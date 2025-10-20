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
    return t.toString().split('.').last;
  }

  ExamType _parseType(String? s) {
    switch (s) {
      case 'subProfessional':
      case 'sub_professional':
        return ExamType.subProfessional;
      case 'professional':
      default:
        return ExamType.professional;
    }
  }

  @override
  Future<MockExamModel> fetchMockExam({
    required ExamType type,
    int? numQuestions,
  }) async {
    final typeStr = _typeToString(type);
    final qsnap = await _firestore
        .collection(examsCollection)
        .where('type', isEqualTo: typeStr)
        .limit(1)
        .get();

    if (qsnap.docs.isEmpty) {
      throw Exception('No mock exam found for type $typeStr');
    }

    final doc = qsnap.docs.first;
    final data = Map<String, dynamic>.from(doc.data());

    // Prefer using model factory when possible
    final mock = MockExamModel.fromMap(data, doc.id);

    // If questions not populated in model (empty), try reading subcollection and rebuild questions using fromMap
    if ((mock.questions.isEmpty)) {
      final qdocs = await doc.reference.collection('questions').get();
      final questions = qdocs.docs
          .map(
            (d) => QuestionModel.fromMap(
              Map<String, dynamic>.from(d.data()),
              d.id,
            ),
          )
          .toList();

      final rebuilt = MockExamModel(
        id: mock.id,
        type: mock.type,
        durationMinutes: mock.durationMinutes,
        questions: questions,
        createdAt: mock.createdAt,
      );

      if (numQuestions != null && rebuilt.questions.length > numQuestions) {
        return MockExamModel(
          id: rebuilt.id,
          type: rebuilt.type,
          durationMinutes: rebuilt.durationMinutes,
          questions: rebuilt.questions
              .sublist(0, numQuestions)
              .cast<QuestionModel>(),
          createdAt: rebuilt.createdAt,
        );
      }
      return rebuilt;
    }

    if (numQuestions != null && mock.questions.length > numQuestions) {
      return MockExamModel(
        id: mock.id,
        type: mock.type,
        durationMinutes: mock.durationMinutes,
        questions: mock.questions
            .sublist(0, numQuestions)
            .cast<QuestionModel>(),
        createdAt: mock.createdAt,
      );
    }

    return mock;
  }

  @override
  Future<ExamResultModel> submitExam(ExamSubmission submission) async {
    // Build ExamSubmissionModel from domain object (use model constructor)
    final subModel = ExamSubmissionModel(
      answers: submission.answers,
      mockExamId: submission.mockExamId,
      userId: submission.userId,
      startedAt: submission.startedAt,
      submittedAt: submission.submittedAt,
    );

    // Fetch exam to grade
    final examDoc = await _firestore
        .collection(examsCollection)
        .doc(subModel.mockExamId)
        .get();
    if (!examDoc.exists) {
      throw Exception('Mock exam not found: ${subModel.mockExamId}');
    }

    // Use model factories to read exam and questions
    final examData = Map<String, dynamic>.from(
      examDoc.data() as Map<String, dynamic>,
    );
    MockExamModel examModel = MockExamModel.fromMap(examData, examDoc.id);

    // If questions embedded are empty, try subcollection
    if (examModel.questions.isEmpty) {
      final qdocs = await examDoc.reference.collection('questions').get();
      final questions = qdocs.docs
          .map(
            (d) => QuestionModel.fromMap(
              Map<String, dynamic>.from(d.data()),
              d.id,
            ),
          )
          .toList();
      examModel = MockExamModel(
        id: examModel.id,
        type: examModel.type,
        durationMinutes: examModel.durationMinutes,
        questions: questions,
        createdAt: examModel.createdAt,
      );
    }

    final questions = examModel.questions;

    final List<QuestionResultModel> qResults = [];
    final Map<QuestionCategory, int> totalByCat = {};
    final Map<QuestionCategory, int> correctByCat = {};

    for (final q in questions) {
      final selected = subModel.answers[q.id];
      final isCorrect = selected != null && selected == q.correctOptionId;

      final qr = QuestionResultModel(
        questionId: q.id,
        selectedOptionId: selected,
        correctOptionId: q.correctOptionId,
        isCorrect: isCorrect,
        explanation: q.explanation,
        category: q.category,
      );

      qResults.add(qr);
      totalByCat[q.category] = (totalByCat[q.category] ?? 0) + 1;
      if (isCorrect) {
        correctByCat[q.category] = (correctByCat[q.category] ?? 0) + 1;
      }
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

    // Create ExamResultModel using model constructors and then persist using toMap()
    final resultModel = ExamResultModel(
      attemptId: '', // will be assigned by Firestore
      mockExamId: subModel.mockExamId,
      userId: subModel.userId,
      totalQuestions: totalQ,
      correctCount: correctCount,
      overallScore: overallScore,
      scoreByCategory: scoreByCategory,
      questionResults: qResults,
      durationTaken: Duration(seconds: durationSeconds),
      completedAt: subModel.submittedAt,
    );

    final toStore = resultModel.toMap();
    // add createdAt server timestamp
    toStore['createdAt'] = Timestamp.fromDate(now);

    final docRef = await _firestore.collection(resultsCollection).add(toStore);
    final storedDoc = await docRef.get();

    // Return model built from stored doc (uses fromDoc -> fromMap internally)
    return ExamResultModel.fromDoc(storedDoc);
  }

  @override
  Future<ExamResultModel> getExamResult(String attemptId) async {
    final doc = await _firestore
        .collection(resultsCollection)
        .doc(attemptId)
        .get();
    if (!doc.exists) throw Exception('Attempt not found: $attemptId');
    // Use model's fromDoc factory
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
