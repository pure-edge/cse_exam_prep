import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart';
import 'package:flutter/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cse_exam_prep_app/firebase_options.dart' as options;

import 'package:cse_exam_prep_app/features/mock_exam/data/models/mock_exam_model.dart';
import 'package:cse_exam_prep_app/features/mock_exam/data/models/question_model.dart';
import 'package:cse_exam_prep_app/features/mock_exam/data/models/option_model.dart';
import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/exam_type.dart';

/// WARNING: Writes to the Firebase project configured by firebase_options.dart.
/// This script adds a single mock exam document into collection "mock_exams".
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: options.DefaultFirebaseOptions.currentPlatform,
  );

  final firestore = FirebaseFirestore.instance;
  final examsColl = firestore.collection('mock_exams');

  final q1 = QuestionModel(
    id: '',
    text: 'What is the capital of France?',
    options: [
      OptionModel(id: 'a', text: 'Paris'),
      OptionModel(id: 'b', text: 'Rome'),
      OptionModel(id: 'c', text: 'Berlin'),
      OptionModel(id: 'd', text: 'Madrid'),
    ],
    correctOptionId: 'a',
    explanation: 'Paris is the capital of France.',
    category: QuestionCategory.generalInfo,
    difficulty: 1,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  final q2 = QuestionModel(
    id: '',
    text: 'If 3x = 12, what is x?',
    options: [
      OptionModel(id: 'a', text: '2'),
      OptionModel(id: 'b', text: '3'),
      OptionModel(id: 'c', text: '4'),
      OptionModel(id: 'd', text: '6'),
    ],
    correctOptionId: 'c',
    explanation: '3x = 12 => x = 4',
    category: QuestionCategory.numerical,
    difficulty: 1,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  final mockExam = MockExamModel(
    id: '',
    type: ExamType.professional,
    durationMinutes: 30,
    questions: [q1, q2],
    createdAt: DateTime.now(),
  );

  try {
    final docRef = await examsColl.add(mockExam.toMap());
    // store id inside document for convenience
    await docRef.update({'id': docRef.id});
    print('Mock exam created: docId=${docRef.id}');
  } catch (e) {
    print('Failed to create mock exam: $e');
  }
}
