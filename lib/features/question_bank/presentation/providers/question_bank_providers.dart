import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/datasources/question_bank_remote_datasource.dart';
import '../../data/datasources/question_bank_remote_datasource_firebase.dart';
import '../../data/repositories/question_bank_repository_impl.dart';
import '../../domain/repositories/question_bank_repository.dart';

import '../../domain/usecases/get_question_by_id.dart';
import '../../domain/usecases/fetch_questions_by_category.dart';
import '../notifier/question_bank_notifier.dart';
import '../state/question_bank_state.dart';

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final questionBankRemoteDataSourceProvider =
    Provider<QuestionBankRemoteDataSource>((ref) {
      return QuestionBankRemoteDataSourceFirebase(
        firestore: ref.read(firestoreProvider),
      );
    });

final questionBankRepositoryProvider = Provider<QuestionBankRepository>((ref) {
  return QuestionBankRepositoryImpl(
    remote: ref.read(questionBankRemoteDataSourceProvider),
  );
});

/* TODO: 
final fetchQuestionsUsecaseProvider = Provider<FetchQuestions>((ref) {
  return FetchQuestions(ref.read(questionBankRepositoryProvider));
});
*/

final getQuestionByIdUsecaseProvider = Provider<GetQuestionById>((ref) {
  return GetQuestionById(ref.read(questionBankRepositoryProvider));
});

final fetchQuestionsByCategoryUsecaseProvider =
    Provider<FetchQuestionsByCategory>((ref) {
      return FetchQuestionsByCategory(ref.read(questionBankRepositoryProvider));
    });

final questionBankNotifierProvider =
    StateNotifierProvider<QuestionBankNotifier, QuestionBankState>((ref) {
      return QuestionBankNotifier(
        // TODO: fetchQuestions: ref.read(fetchQuestionsUsecaseProvider),
        getQuestionById: ref.read(getQuestionByIdUsecaseProvider),
        fetchQuestionsByCategory: ref.read(
          fetchQuestionsByCategoryUsecaseProvider,
        ),
      );
    });
