import 'package:flutter/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cse_exam_prep_app/firebase_options.dart' as options;

import 'package:cse_exam_prep_app/features/progress/data/models/progress_summary_model.dart';
import 'package:cse_exam_prep_app/features/progress/data/models/category_progress_model.dart';
import 'package:cse_exam_prep_app/features/progress/data/models/performance_entry_model.dart';
import 'package:cse_exam_prep_app/features/progress/data/models/weak_area_model.dart';
import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart';

/// WARNING: Writes to the Firebase project configured by firebase_options.dart.
/// This script creates demo progress summaries in "progress_summaries" collection.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: options.DefaultFirebaseOptions.currentPlatform,
  );

  final firestore = FirebaseFirestore.instance;
  final summariesColl = firestore.collection('progress_summaries');

  // Example userId (must match a seeded user or your UAT account)
  const demoUserId = 'huSQzdwr5ocn9qlNIoCyAi80qcB3';

  final categoryBreakdown = [
    CategoryProgressModel(
      category: QuestionCategory.verbal,
      attempts: 10,
      correct: 6,
      accuracy: 60.0,
      averageScore: 60.0,
    ),
    CategoryProgressModel(
      category: QuestionCategory.numerical,
      attempts: 8,
      correct: 5,
      accuracy: 62.5,
      averageScore: 62.5,
    ),
  ];

  final trend = [
    PerformanceEntryModel(
      timestamp: DateTime.now().subtract(Duration(days: 14)),
      score: 55.0,
      attempts: 1,
    ),
    PerformanceEntryModel(
      timestamp: DateTime.now().subtract(Duration(days: 7)),
      score: 65.0,
      attempts: 1,
    ),
    PerformanceEntryModel(timestamp: DateTime.now(), score: 70.0, attempts: 1),
  ];

  final weakAreas = [
    WeakAreaModel(
      category: QuestionCategory.analytical,
      accuracy: 40.0,
      attempts: 5,
      note: 'Needs practice on logic',
    ),
  ];

  final summary = ProgressSummaryModel(
    userId: demoUserId,
    totalPracticeAttempts: 18,
    totalCorrect: 11,
    overallAverageScore: 62.5,
    categoryBreakdown: categoryBreakdown,
    trend: trend,
    weakAreas: weakAreas,
  );

  try {
    // Use document id = userId so getProgressSummary can read by doc id
    await summariesColl.doc(demoUserId).set(summary.toMap());
    print('Wrote progress summary for user $demoUserId');
  } catch (e) {
    print('Failed to write progress summary: $e');
  }
}
