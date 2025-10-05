import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../mock_exam/data/models/question_model.dart';
import '../../../mock_exam/domain/entities/category.dart';
import '../models/practice_answer_model.dart';
import '../models/practice_progress_model.dart';
import 'question_bank_remote_datasource.dart';

class QuestionBankRemoteDataSourceFirebase
    implements QuestionBankRemoteDataSource {
  final FirebaseFirestore _firestore;
  final String questionsCollection;
  final String practiceAttemptsCollection;
  final String usersCollection;

  QuestionBankRemoteDataSourceFirebase({
    FirebaseFirestore? firestore,
    this.questionsCollection = 'questions',
    this.practiceAttemptsCollection = 'practice_attempts',
    this.usersCollection = 'users',
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  String categoryToString(QuestionCategory c) => c.toString().split('.').last;

  @override
  Future<List<QuestionModel>> fetchQuestionsByCategory({
    required QuestionCategory category,
    int? limit,
    int? offset,
  }) async {
    final categoryStr = categoryToString(category);
    Query q = _firestore
        .collection(questionsCollection)
        .where('category', isEqualTo: categoryStr);
    if (limit != null) q = q.limit(limit);
    // offset handling via startAfterDocument would require paging cursors; simple offset fetch:
    if (offset != null && offset > 0) {
      q = q
          .limit((offset + (limit ?? 50)))
          .orderBy(FieldPath.documentId); // best-effort
    }
    final snap = await q.get();
    return snap.docs.map((d) {
      final data = Map<String, dynamic>.from(d.data() as Map<String, dynamic>);
      return QuestionModel.fromMap(data, d.id);
    }).toList();
  }

  @override
  Future<QuestionModel> getQuestionById(String questionId) async {
    final doc = await _firestore
        .collection(questionsCollection)
        .doc(questionId)
        .get();
    if (!doc.exists) throw Exception('Question not found: $questionId');
    return QuestionModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  @override
  Future<PracticeAnswerModel> submitPracticeAnswer({
    required String userId,
    required String questionId,
    required String selectedOptionId,
  }) async {
    // fetch question
    final questionDoc = await _firestore
        .collection(questionsCollection)
        .doc(questionId)
        .get();
    if (!questionDoc.exists) throw Exception('Question not found: $questionId');
    final question = QuestionModel.fromMap(
      questionDoc.data() as Map<String, dynamic>,
      questionDoc.id,
    );

    final isCorrect = selectedOptionId == question.correctOptionId;
    final now = DateTime.now();

    final attempt = PracticeAnswerModel(
      questionId: questionId,
      selectedOptionId: selectedOptionId,
      correctOptionId: question.correctOptionId,
      isCorrect: isCorrect,
      answeredAt: now,
      category: question.category,
    );

    final map = attempt.toMap();
    // store under practice_attempts with userId field for easier querying
    final docRef = await _firestore.collection(practiceAttemptsCollection).add({
      ...map,
      'userId': userId,
      'questionId': questionId,
    });

    // Optionally also keep a per-user subcollection for faster queries:
    await _firestore
        .collection(usersCollection)
        .doc(userId)
        .collection('practice_attempts')
        .doc(docRef.id)
        .set({...map, 'questionId': questionId});

    return attempt;
  }

  @override
  Future<void> markQuestionForReview({
    required String userId,
    required String questionId,
  }) async {
    final docRef = _firestore
        .collection(usersCollection)
        .doc(userId)
        .collection('marked_questions')
        .doc(questionId);
    await docRef.set({
      'questionId': questionId,
      'markedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> unmarkQuestionForReview({
    required String userId,
    required String questionId,
  }) async {
    final docRef = _firestore
        .collection(usersCollection)
        .doc(userId)
        .collection('marked_questions')
        .doc(questionId);
    await docRef.delete();
  }

  @override
  Future<List<QuestionModel>> getMarkedQuestions({
    required String userId,
    int? limit,
    int? offset,
  }) async {
    final coll = _firestore
        .collection(usersCollection)
        .doc(userId)
        .collection('marked_questions');
    Query q = coll.orderBy('markedAt', descending: true);
    if (limit != null) q = q.limit(limit);
    final snap = await q.get();
    final ids = snap.docs.map((d) => d.id).toList();
    if (ids.isEmpty) return [];
    // fetch question docs in batch
    final futures = ids.map(
      (id) => _firestore.collection(questionsCollection).doc(id).get(),
    );
    final docs = await Future.wait(futures);
    return docs
        .where((d) => d.exists)
        .map(
          (d) => QuestionModel.fromMap(d.data() as Map<String, dynamic>, d.id),
        )
        .toList();
  }

  @override
  Future<PracticeProgressModel> getPracticeProgress({
    required String userId,
  }) async {
    // fetch attempts and compute aggregated progress server-side (client-side here)
    final attempts = await fetchPracticeAttempts(userId: userId, limit: 1000);
    int total = attempts.length;
    int correct = attempts.where((a) => a.isCorrect).length;
    final Map<QuestionCategory, int> attemptsByCat = {};
    final Map<QuestionCategory, int> correctByCat = {};
    for (final a in attempts) {
      attemptsByCat[a.category] = (attemptsByCat[a.category] ?? 0) + 1;
      if (a.isCorrect)
        correctByCat[a.category] = (correctByCat[a.category] ?? 0) + 1;
    }

    final Map<QuestionCategory, double> accuracyByCat = {};
    attemptsByCat.forEach((cat, at) {
      final corr = correctByCat[cat] ?? 0;
      accuracyByCat[cat] = at == 0 ? 0.0 : (corr / at) * 100.0;
    });

    final progress = PracticeProgressModel(
      userId: userId,
      totalAttempts: total,
      correctCount: correct,
      attemptsByCategory: attemptsByCat,
      correctByCategory: correctByCat,
      lastUpdated: attempts.isNotEmpty ? attempts.first.answeredAt : null,
    );

    return progress;
  }

  @override
  Future<List<PracticeAnswerModel>> fetchPracticeAttempts({
    required String userId,
    int? limit,
  }) async {
    Query q = _firestore
        .collection(practiceAttemptsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('answeredAt', descending: true);
    if (limit != null) q = q.limit(limit);
    final snap = await q.get();
    return snap.docs.map((d) {
      final m = Map<String, dynamic>.from(d.data() as Map<String, dynamic>);
      return PracticeAnswerModel.fromMap(m);
    }).toList();
  }
}
