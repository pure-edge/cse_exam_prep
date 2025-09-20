import 'package:equatable/equatable.dart';
import 'option.dart';
import 'category.dart';

class Question extends Equatable {
  final String id;
  final String text;
  final List<Option> options;
  final String correctOptionId;
  final String? explanation;
  final QuestionCategory category;
  final int? difficulty; // optional difficulty 1-5
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctOptionId,
    required this.category,
    this.explanation,
    this.difficulty,
    this.createdAt,
    this.updatedAt,
  });

  Question copyWith({
    String? id,
    String? text,
    List<Option>? options,
    String? correctOptionId,
    String? explanation,
    QuestionCategory? category,
    int? difficulty,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Question(
      id: id ?? this.id,
      text: text ?? this.text,
      options: options ?? this.options,
      correctOptionId: correctOptionId ?? this.correctOptionId,
      explanation: explanation ?? this.explanation,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    text,
    options,
    correctOptionId,
    explanation,
    category,
    difficulty,
    createdAt,
    updatedAt,
  ];
}
