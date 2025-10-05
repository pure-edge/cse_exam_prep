import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/progress_summary_model.dart';
import '../models/category_progress_model.dart';
import '../models/performance_entry_model.dart';
import '../models/weak_area_model.dart';
import 'progress_remote_datasource.dart';

class ProgressRemoteDataSourceFirebase implements ProgressRemoteDataSource {
  final FirebaseFirestore _firestore;
  final String summariesCollection;
  final String practiceAttemptsCollection;
  final String examResultsCollection;

  ProgressRemoteDataSourceFirebase({
    FirebaseFirestore? firestore,
    this.summariesCollection = 'progress_summaries',
    this.practiceAttemptsCollection = 'practice_attempts',
    this.examResultsCollection = 'exam_results',
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<ProgressSummaryModel> getProgressSummary({
    required String userId,
    bool includeCategoryBreakdown = false,
    bool includeTrend = false,
  }) async {
    // Try fetching summary directly
    final doc = await _firestore
        .collection(summariesCollection)
        .doc(userId)
        .get();

    if (doc.exists && doc.data() != null) {
      return ProgressSummaryModel.fromMap(
        Map<String, dynamic>.from(doc.data()!),
      );
    }

    // Otherwise, compute fallback values
    final attempts = await _firestore
        .collection(practiceAttemptsCollection)
        .where('userId', isEqualTo: userId)
        .get();

    final examSnap = await _firestore
        .collection(examResultsCollection)
        .where('userId', isEqualTo: userId)
        .get();

    final practiceDocs = attempts.docs;
    final examDocs = examSnap.docs;

    final totalAttempts = practiceDocs.length;
    final totalCorrect = practiceDocs
        .where((d) => (d.data()['isCorrect'] == true))
        .length;

    double overallAverageScore = 0.0;
    if (examDocs.isNotEmpty) {
      final scores = examDocs
          .map((d) => (d.data()['overallScore'] as num?)?.toDouble() ?? 0.0)
          .toList();
      overallAverageScore = scores.reduce((a, b) => a + b) / scores.length;
    }

    List<CategoryProgressModel>? categoryBreakdown;
    if (includeCategoryBreakdown) {
      final Map<String, Map<String, dynamic>> grouped = {};

      for (final d in practiceDocs) {
        final data = Map<String, dynamic>.from(d.data());
        final cat = data['category'] as String? ?? 'generalInfo';
        grouped.putIfAbsent(
          cat,
          () => {
            'category': cat,
            'attempts': 0,
            'correct': 0,
            'accuracy': 0.0,
            'averageScore': 0.0,
          },
        );

        grouped[cat]!['attempts'] = (grouped[cat]!['attempts'] as int) + 1;

        if (data['isCorrect'] == true) {
          grouped[cat]!['correct'] = (grouped[cat]!['correct'] as int) + 1;
        }
      }

      categoryBreakdown = grouped.values.map((map) {
        final attempts = (map['attempts'] as int);
        final correct = (map['correct'] as int);
        final accuracy = attempts == 0 ? 0.0 : (correct / attempts) * 100.0;
        map['accuracy'] = accuracy;
        map['averageScore'] = accuracy;
        return CategoryProgressModel.fromMap(map);
      }).toList();
    }

    List<PerformanceEntryModel>? trend;
    if (includeTrend) {
      trend =
          examDocs
              .map(
                (d) => PerformanceEntryModel.fromMap(
                  Map<String, dynamic>.from(d.data()),
                ),
              )
              .toList()
            ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }

    return ProgressSummaryModel(
      userId: userId,
      totalPracticeAttempts: totalAttempts,
      totalCorrect: totalCorrect,
      overallAverageScore: overallAverageScore,
      categoryBreakdown: categoryBreakdown,
      trend: trend,
      weakAreas: null,
    );
  }

  @override
  Future<List<CategoryProgressModel>> getCategoryBreakdown({
    required String userId,
  }) async {
    final attempts = await _firestore
        .collection(practiceAttemptsCollection)
        .where('userId', isEqualTo: userId)
        .get();

    final Map<String, Map<String, dynamic>> grouped = {};

    for (final d in attempts.docs) {
      final data = Map<String, dynamic>.from(d.data());
      final cat = data['category'] as String? ?? 'generalInfo';
      grouped.putIfAbsent(
        cat,
        () => {
          'category': cat,
          'attempts': 0,
          'correct': 0,
          'accuracy': 0.0,
          'averageScore': 0.0,
        },
      );

      grouped[cat]!['attempts'] = (grouped[cat]!['attempts'] as int) + 1;

      if (data['isCorrect'] == true) {
        grouped[cat]!['correct'] = (grouped[cat]!['correct'] as int) + 1;
      }
    }

    return grouped.values.map((map) {
      final attempts = (map['attempts'] as int);
      final correct = (map['correct'] as int);
      final accuracy = attempts == 0 ? 0.0 : (correct / attempts) * 100.0;
      map['accuracy'] = accuracy;
      map['averageScore'] = accuracy;
      return CategoryProgressModel.fromMap(map);
    }).toList();
  }

  @override
  Future<List<PerformanceEntryModel>> fetchTrend({
    required String userId,
    DateTime? from,
    DateTime? to,
  }) async {
    Query q = _firestore
        .collection(examResultsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('completedAt', descending: false);

    if (from != null) q = q.startAt([Timestamp.fromDate(from)]);
    if (to != null) q = q.endAt([Timestamp.fromDate(to)]);

    final snap = await q.get();
    return snap.docs.map((d) {
      final raw = d.data() as Map<String, dynamic>; // 👈 Explicit cast
      return PerformanceEntryModel.fromMap(raw);
    }).toList();
  }

  @override
  Future<List<WeakAreaModel>> getWeakAreas({
    required String userId,
    int? limit,
  }) async {
    final breakdown = await getCategoryBreakdown(userId: userId);

    final weak = breakdown.map((c) => WeakAreaModel.fromMap(c.toMap())).toList()
      ..sort((a, b) => a.accuracy.compareTo(b.accuracy));

    if (limit != null && weak.length > limit) {
      return weak.sublist(0, limit);
    }
    return weak;
  }

  @override
  Future<List<PerformanceEntryModel>> fetchCategoryHistory({
    required String userId,
    required String category,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    Query q = _firestore
        .collection(practiceAttemptsCollection)
        .where('userId', isEqualTo: userId)
        .where('category', isEqualTo: category)
        .orderBy('answeredAt', descending: false);

    if (limit != null) q = q.limit(limit);

    final snap = await q.get();

    return snap.docs.map((d) {
      final map = Map<String, dynamic>.from(d.data() as Map<String, dynamic>);
      // Wrap into PerformanceEntryModel using fromMap
      return PerformanceEntryModel.fromMap({
        'timestamp': map['answeredAt'],
        'score': (map['isCorrect'] == true) ? 100.0 : 0.0,
        'attempts': 1,
      });
    }).toList();
  }
}
