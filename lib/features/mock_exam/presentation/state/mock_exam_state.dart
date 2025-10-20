import 'package:equatable/equatable.dart';
import '../../domain/entities/mock_exam.dart';
import '../../domain/entities/exam_result.dart';

enum MockExamStatus {
  initial,
  loading,
  loaded,
  submitting,
  submitted,
  fetchingAttempts,
  attemptsLoaded,
  error,
}

class MockExamState extends Equatable {
  final MockExamStatus status;
  final MockExam? currentExam;
  final ExamResult? lastResult;
  final List<ExamResult>? userAttempts;
  final String? errorMessage;

  const MockExamState({
    this.status = MockExamStatus.initial,
    this.currentExam,
    this.lastResult,
    this.userAttempts,
    this.errorMessage,
  });

  MockExamState copyWith({
    MockExamStatus? status,
    MockExam? currentExam,
    ExamResult? lastResult,
    List<ExamResult>? userAttempts,
    String? errorMessage,
  }) {
    return MockExamState(
      status: status ?? this.status,
      currentExam: currentExam ?? this.currentExam,
      lastResult: lastResult ?? this.lastResult,
      userAttempts: userAttempts ?? this.userAttempts,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    currentExam,
    lastResult,
    userAttempts,
    errorMessage,
  ];
}
