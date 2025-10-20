import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../domain/entities/mock_exam.dart';
import '../../domain/entities/exam_result.dart';
import '../../domain/entities/exam_submission.dart';
import '../../domain/entities/exam_type.dart';
import '../../domain/usecases/fetch_mock_exam.dart';
import '../../domain/usecases/submit_exam.dart';
import '../../domain/usecases/get_exam_result.dart';
import '../../domain/usecases/fetch_user_attempts.dart';
import '../../../../core/error/failure.dart';
import '../state/mock_exam_state.dart';

class MockExamNotifier extends StateNotifier<MockExamState> {
  // All domain usecases present as attributes
  final FetchMockExam fetchMockExamUsecase;
  final SubmitExam submitExamUsecase;
  final GetExamResult getExamResultUsecase;
  final FetchUserAttempts fetchUserAttemptsUsecase;

  MockExamNotifier({
    required this.fetchMockExamUsecase,
    required this.submitExamUsecase,
    required this.getExamResultUsecase,
    required this.fetchUserAttemptsUsecase,
  }) : super(const MockExamState());

  Future<void> loadMockExam({required ExamType type, int? numQuestions}) async {
    state = state.copyWith(status: MockExamStatus.loading, errorMessage: null);
    final Either<Failure, MockExam> res = await fetchMockExamUsecase(
      type: type,
      numQuestions: numQuestions,
    );
    res.fold(
      (f) => state = state.copyWith(
        status: MockExamStatus.error,
        errorMessage: f.message,
      ),
      (exam) => state = state.copyWith(
        status: MockExamStatus.loaded,
        currentExam: exam,
      ),
    );
  }

  Future<void> submitExam(ExamSubmission submission) async {
    state = state.copyWith(
      status: MockExamStatus.submitting,
      errorMessage: null,
    );
    final Either<Failure, ExamResult> res = await submitExamUsecase(submission);
    res.fold(
      (f) => state = state.copyWith(
        status: MockExamStatus.error,
        errorMessage: f.message,
      ),
      (result) => state = state.copyWith(
        status: MockExamStatus.submitted,
        lastResult: result,
      ),
    );
  }

  Future<void> fetchAttemptById(String attemptId) async {
    state = state.copyWith(status: MockExamStatus.loading, errorMessage: null);
    final Either<Failure, ExamResult> res = await getExamResultUsecase(
      attemptId,
    );
    res.fold(
      (f) => state = state.copyWith(
        status: MockExamStatus.error,
        errorMessage: f.message,
      ),
      (result) => state = state.copyWith(
        status: MockExamStatus.submitted,
        lastResult: result,
      ),
    );
  }

  Future<void> fetchUserAttempts({required String userId, int? limit}) async {
    state = state.copyWith(
      status: MockExamStatus.fetchingAttempts,
      errorMessage: null,
    );
    final Either<Failure, List<ExamResult>> res =
        await fetchUserAttemptsUsecase(userId: userId, limit: limit);
    res.fold(
      (f) => state = state.copyWith(
        status: MockExamStatus.error,
        errorMessage: f.message,
      ),
      (list) => state = state.copyWith(
        status: MockExamStatus.attemptsLoaded,
        userAttempts: list,
      ),
    );
  }
}
