import 'package:equatable/equatable.dart';

class Option extends Equatable {
  final String id;
  final String text;

  const Option({required this.id, required this.text});

  @override
  List<Object?> get props => [id, text];
}
