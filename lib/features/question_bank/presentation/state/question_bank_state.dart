import 'package:equatable/equatable.dart';
import 'package:cse_exam_prep_app/features/mock_exam/domain/entities/question.dart';

enum QuestionBankStatus {
  initial,
  loading,
  loaded,
  searching,
  adding,
  updating,
  deleting,
  error,
}

class QuestionBankState extends Equatable {
  final QuestionBankStatus status;
  final List<Question>? questions;
  final Question? selectedQuestion;
  final String? errorMessage;

  const QuestionBankState({
    this.status = QuestionBankStatus.initial,
    this.questions,
    this.selectedQuestion,
    this.errorMessage,
  });

  QuestionBankState copyWith({
    QuestionBankStatus? status,
    List<Question>? questions,
    Question? selectedQuestion,
    String? errorMessage,
  }) {
    return QuestionBankState(
      status: status ?? this.status,
      questions: questions ?? this.questions,
      selectedQuestion: selectedQuestion ?? this.selectedQuestion,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    questions,
    selectedQuestion,
    errorMessage,
  ];
}
