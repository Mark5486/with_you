import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/errors/failure_localizer.dart';
import 'package:with_you/core/utils/reading_language_detector.dart';
import 'package:with_you/features/pasted_text/presentation/cubit/pasted_text_state.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class PastedTextCubit extends Cubit<PastedTextState> {
  PastedTextCubit(this._saveReadingUseCase, {AppLocalizations? strings})
    : _strings = strings ?? localizationsForCode(null),
      super(const PastedTextEditing());

  final SaveReadingUseCase _saveReadingUseCase;

  final AppLocalizations _strings;

  void updateText(String text) {
    if (state is PastedTextSaving) return;

    emit(PastedTextEditing(text: text));
  }

  Future<void> submit({required String emptyErrorMessage}) async {
    final currentState = state;

    if (currentState is PastedTextSaving) return;

    final rawText = _textOf(currentState);
    final text = rawText.trim();

    if (text.isEmpty) {
      emit(
        PastedTextEditing(text: rawText, validationError: emptyErrorMessage),
      );
      return;
    }

    emit(PastedTextSaving());

    final reading = Reading(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: text,
      language: ReadingLanguageDetector.detect(text),
      capturedAt: DateTime.now(),
    );

    final result = await _saveReadingUseCase(reading: reading);

    if (isClosed) return;

    result.fold(
      (failure) => emit(
        PastedTextError(
          message: localizeFailure(failure.kind, _strings),
          text: text,
        ),
      ),
      (saved) => emit(PastedTextSaved(saved.id)),
    );
  }

  String _textOf(PastedTextState currentState) {
    if (currentState is PastedTextEditing) return currentState.text;

    if (currentState is PastedTextError) return currentState.text;

    return '';
  }
}
