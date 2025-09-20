import 'package:equatable/equatable.dart';
import 'question.dart';
// Update the import path below to the correct location of exam_type.dart
import 'exam_type.dart';

class MockExam extends Equatable {
  final String id;
  final ExamType type;
  final int durationMinutes;
  final List<Question> questions;
  final DateTime? createdAt;

  const MockExam({
    required this.id,
    required this.type,
    required this.durationMinutes,
    required this.questions,
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, type, durationMinutes, questions, createdAt];
}
