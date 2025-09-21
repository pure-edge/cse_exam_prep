import '../../domain/entities/option.dart';

class OptionModel extends Option {
  const OptionModel({required super.id, required super.text});

  factory OptionModel.fromMap(Map<String, dynamic> map) {
    return OptionModel(
      id: map['id'] as String? ?? '',
      text: map['text'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {'id': id, 'text': text};
}
