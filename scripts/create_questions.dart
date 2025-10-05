import 'package:flutter/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cse_exam_prep_app/firebase_options.dart';

import 'package:cse_exam_prep_app/features/mock_exam/data/models/question_model.dart';
import 'package:cse_exam_prep_app/features/mock_exam/data/models/option_model.dart';
import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart';

/// Script to create an initial set of questions in Firestore.
/// WARNING: This writes to the Firebase project configured by firebase_options.dart (production if configured).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final firestore = FirebaseFirestore.instance;
  final questionsColl = firestore.collection('questions');

  final sampleQuestions = <QuestionModel>[
    QuestionModel(
      id: '',
      text: 'Which word is the closest in meaning to "abate"?',
      options: [
        OptionModel(id: 'a', text: 'Increase'),
        OptionModel(id: 'b', text: 'Lessen'),
        OptionModel(id: 'c', text: 'Maintain'),
        OptionModel(id: 'd', text: 'Celebrate'),
      ],
      correctOptionId: 'b',
      explanation: 'Abate means to lessen or reduce in intensity.',
      category: QuestionCategory.verbal,
      difficulty: 2,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    QuestionModel(
      id: '',
      text:
          'If a train travels 120 km in 1.5 hours, what is its average speed in km/h?',
      options: [
        OptionModel(id: 'a', text: '60'),
        OptionModel(id: 'b', text: '70'),
        OptionModel(id: 'c', text: '80'),
        OptionModel(id: 'd', text: '90'),
      ],
      correctOptionId: 'c',
      explanation: '120 km / 1.5 h = 80 km/h.',
      category: QuestionCategory.numerical,
      difficulty: 1,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    QuestionModel(
      id: '',
      text:
          'If all Bloops are Razzies and some Razzies are Lazzies, which statement is valid?',
      options: [
        OptionModel(id: 'a', text: 'All Bloops are Lazzies'),
        OptionModel(id: 'b', text: 'Some Bloops may be Lazzies'),
        OptionModel(id: 'c', text: 'No Bloops are Lazzies'),
        OptionModel(id: 'd', text: 'All Lazzies are Bloops'),
      ],
      correctOptionId: 'b',
      explanation:
          'From the premises we can only deduce that some Bloops may be Lazzies.',
      category: QuestionCategory.analytical,
      difficulty: 3,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];

  print(
    'About to upload ${sampleQuestions.length} questions to collection "questions".',
  );
  for (final q in sampleQuestions) {
    try {
      final docRef = await questionsColl.add(q.toMap());
      // Optionally set the id field inside the document (useful if your app expects an id property inside doc)
      await docRef.update({'id': docRef.id});
      print('Uploaded question "${q.text}" -> docId=${docRef.id}');
    } catch (e, st) {
      print('Failed to upload question "${q.text}": $e\n$st');
    }
  }

  print('Done.');
}
