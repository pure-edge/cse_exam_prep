import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart';
import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/question.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/get_question_by_id.dart';
import '../../domain/usecases/fetch_questions_by_category.dart';
import '../state/question_bank_state.dart';

class QuestionBankNotifier extends StateNotifier<QuestionBankState> {
  // All domain usecases present as attributes
  // TODO: final FetchQuestions fetchQuestions;
  final GetQuestionById getQuestionById;
  final FetchQuestionsByCategory fetchQuestionsByCategory;

  QuestionBankNotifier({
    required this.getQuestionById,
    required this.fetchQuestionsByCategory,
  }) : super(const QuestionBankState());

  /* TODO: 
  Future<void> loadAll({int? limit}) async {
    state = state.copyWith(
      status: QuestionBankStatus.loading,
      errorMessage: null,
    );
    final Either<Failure, List<Question>> res = await fetchQuestions(
      /* may accept params */
    );
    res.fold(
      (f) => state = state.copyWith(
        status: QuestionBankStatus.error,
        errorMessage: f.message,
      ),
      (list) => state = state.copyWith(
        status: QuestionBankStatus.loaded,
        questions: list,
      ),
    );
  }
  */

  Future<void> loadByCategory(
    QuestionCategory category, {
    int? limit,
    int? offset,
  }) async {
    state = state.copyWith(
      status: QuestionBankStatus.loading,
      errorMessage: null,
    );
    final Either<Failure, List<Question>> res = await fetchQuestionsByCategory(
      category: category,
      limit: limit,
      offset: offset,
    );
    res.fold(
      (f) => state = state.copyWith(
        status: QuestionBankStatus.error,
        errorMessage: f.message,
      ),
      (list) => state = state.copyWith(
        status: QuestionBankStatus.loaded,
        questions: list,
      ),
    );
  }

  Future<void> getQuestion(String id) async {
    state = state.copyWith(
      status: QuestionBankStatus.loading,
      errorMessage: null,
    );
    final Either<Failure, Question> res = await getQuestionById(id);
    res.fold(
      (f) => state = state.copyWith(
        status: QuestionBankStatus.error,
        errorMessage: f.message,
      ),
      (q) => state = state.copyWith(
        status: QuestionBankStatus.loaded,
        selectedQuestion: q,
      ),
    );
  }
}
