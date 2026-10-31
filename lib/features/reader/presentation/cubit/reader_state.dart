
import 'package:equatable/equatable.dart';

import '../../domain/entities/reading.dart';

abstract class ReaderState extends Equatable {
  const ReaderState();

  @override
  List<Object?> get props => [];
}

class ReaderInitial extends ReaderState {}


class ReaderCamera extends ReaderState {
  const ReaderCamera({
    this.isInitializing = true,
    this.isTorchOn = false,
    this.isTorchAvailable = false,
  });

  final bool isInitializing;

  final bool isTorchOn;

  final bool isTorchAvailable;

  ReaderCamera copyWith({
    bool? isInitializing,
    bool? isTorchOn,
    bool? isTorchAvailable,
  }) {
    return ReaderCamera(
      isInitializing: isInitializing ?? this.isInitializing,
      isTorchOn: isTorchOn ?? this.isTorchOn,
      isTorchAvailable: isTorchAvailable ?? this.isTorchAvailable,
    );
  }

  @override
  List<Object?> get props => [isInitializing, isTorchOn, isTorchAvailable];
}

class ReaderLoading extends ReaderState {}

class ReaderSuccess extends ReaderState {
  const ReaderSuccess({
    required this.reading,
    this.isSaving = false,
    this.saveError,
    this.speakError,
    this.ttsState = TtsPlaybackState.idle,
    this.highlightedWordIndex = -1,
  });

  final Reading reading;

  final bool isSaving;

  final String? saveError;

  final String? speakError;

  final TtsPlaybackState ttsState;

  final int highlightedWordIndex;

  ReaderSuccess copyWith({
    Reading? reading,
    bool? isSaving,
    String? saveError,
    bool clearSaveError = false,
    String? speakError,
    bool clearSpeakError = false,
    TtsPlaybackState? ttsState,
    int? highlightedWordIndex,
  }) {
    return ReaderSuccess(
      reading: reading ?? this.reading,
      isSaving: isSaving ?? this.isSaving,
      saveError: clearSaveError ? null : saveError ?? this.saveError,
      speakError: clearSpeakError ? null : speakError ?? this.speakError,
      ttsState: ttsState ?? this.ttsState,
      highlightedWordIndex: highlightedWordIndex ?? this.highlightedWordIndex,
    );
  }

  @override
  List<Object?> get props => [
    reading,
    isSaving,
    saveError,
    speakError,
    ttsState,
    highlightedWordIndex,
  ];
}

class ReaderError extends ReaderState {
  const ReaderError(this.message, {this.isPermissionDenied = false});

  final String message;



  final bool isPermissionDenied;

  @override
  List<Object?> get props => [message, isPermissionDenied];
}

enum TtsPlaybackState { idle, speaking, paused, completed }
