import 'package:equatable/equatable.dart';

abstract class PastedTextState extends Equatable {
  const PastedTextState();

  @override
  List<Object?> get props => [];
}

class PastedTextEditing extends PastedTextState {
  const PastedTextEditing({this.text = '', this.validationError});

  final String text;

  final String? validationError;

  bool get canSubmit => text.trim().isNotEmpty;

  @override
  List<Object?> get props => [text, validationError];
}

class PastedTextSaving extends PastedTextState {}

class PastedTextSaved extends PastedTextState {
  const PastedTextSaved(this.readingId);

  final String readingId;

  @override
  List<Object?> get props => [readingId];
}

class PastedTextError extends PastedTextState {
  const PastedTextError({required this.message, required this.text});

  final String message;

  final String text;

  @override
  List<Object?> get props => [message, text];
}
