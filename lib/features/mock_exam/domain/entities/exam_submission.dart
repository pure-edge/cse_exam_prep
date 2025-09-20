import 'package:equatable/equatable.dart';

class ExamSubmission extends Equatable {
  /// questionId -> selectedOptionId
  final Map<String, String> answers;
  final String mockExamId;
  final String userId;
  final DateTime startedAt;
  final DateTime submittedAt;

  const ExamSubmission({
    required this.answers,
    required this.mockExamId,
    required this.userId,
    required this.startedAt,
    required this.submittedAt,
  });

  @override
  List<Object?> get props => [
    answers,
    mockExamId,
    userId,
    startedAt,
    submittedAt,
  ];
}
