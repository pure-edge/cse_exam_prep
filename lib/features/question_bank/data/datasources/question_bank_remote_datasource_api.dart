import 'package:cse_exam_prep_app/features/mock_exam/data/models/question_model.dart';
import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/category.dart';
import 'package:cse_exam_prep_app/features/question_bank/data/datasources/question_bank_remote_datasource_mysql.dart';
import 'package:cse_exam_prep_app/features/question_bank/data/models/practice_answer_model.dart';
import 'package:cse_exam_prep_app/features/question_bank/data/models/practice_progress_model.dart';

class QuestionBankRemoteDatasourceApi
    implements QuestionBankRemoteDatasourceMysql {
  @override
  Future<List<PracticeAnswerModel>> fetchPracticeAttempts({
    required String userId,
    int? limit,
  }) {
    // HTTPS methods: GET
    throw UnimplementedError();
  }

  @override
  Future<List<QuestionModel>> fetchQuestionsByCategory({
    required QuestionCategory category,
    int? limit,
    int? offset,
  }) {
    // TODO: implement fetchQuestionsByCategory
    throw UnimplementedError();
  }

  @override
  Future<List<QuestionModel>> getMarkedQuestions({
    required String userId,
    int? limit,
    int? offset,
  }) {
    // TODO: implement getMarkedQuestions
    throw UnimplementedError();
  }

  @override
  Future<PracticeProgressModel> getPracticeProgress({required String userId}) {
    // TODO: implement getPracticeProgress
    throw UnimplementedError();
  }

  @override
  Future<QuestionModel> getQuestionById(String questionId) {
    // TODO: implement getQuestionById
    throw UnimplementedError();
  }

  @override
  Future<void> markQuestionForReview({
    required String userId,
    required String questionId,
  }) {
    // TODO: implement markQuestionForReview
    throw UnimplementedError();
  }

  @override
  Future<PracticeAnswerModel> submitPracticeAnswer({
    required String userId,
    required String questionId,
    required String selectedOptionId,
  }) {
    // TODO: implement submitPracticeAnswer
    throw UnimplementedError();
  }

  @override
  Future<void> unmarkQuestionForReview({
    required String userId,
    required String questionId,
  }) {
    // TODO: implement unmarkQuestionForReview
    throw UnimplementedError();
  }
}
