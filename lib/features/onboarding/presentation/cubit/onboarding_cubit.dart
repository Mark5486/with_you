import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

import '../../domain/usecases/complete_onboarding_usecase.dart';
import 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(
    this._completeOnboardingUseCase, {
    required TextToSpeechService ttsService,
    AppLocalizations? strings,
  }) : _ttsService = ttsService,
       _strings = strings ?? localizationsForCode(null),
       super(const OnboardingState()) {
    _listenToTts();

    unawaited(_speakCurrentStep());
  }

  final CompleteOnboardingUseCase _completeOnboardingUseCase;

  final TextToSpeechService _ttsService;

  final AppLocalizations _strings;

  StreamSubscription<TtsState>? _ttsStateSubscription;

  Future<void> nextStep() async {
    final currentState = state;

    if (currentState.isLastStep || currentState.isFinishing) return;

    await _ttsService.stop();

    if (isClosed) return;

    final latest = state;

    final next = OnboardingStep.values[currentState.step.index + 1];

    emit(latest.copyWith(step: next));
    unawaited(_speakCurrentStep());
  }

  Future<void> skipAll() async {
    if (state.isFinishing) return;

    await finishOnboarding();
  }

  Future<void> replayCurrentStep() async {
    if (state.isFinishing) return;

    unawaited(_speakCurrentStep());
  }

  Future<void> finishOnboarding() async {
    final currentState = state;

    if (currentState.isFinishing || currentState.isFinished) return;

    emit(currentState.copyWith(isFinishing: true));

    try {
      await _ttsService.stop();

      await _completeOnboardingUseCase();

      if (isClosed) return;

      emit(state.copyWith(isFinishing: false, isFinished: true));
    } catch (error) {
      if (isClosed) return;

      emit(
        state.copyWith(
          isFinishing: false,
          error: _strings.onboardingSaveFailed,
        ),
      );
    }
  }

  Future<void> _speakCurrentStep() async {
    final currentState = state;

    if (isClosed) return;

    emit(currentState.copyWith(isSpeaking: true));

    try {
      await _ttsService.speak(_stepExplanation(currentState.step));
    } catch (_) {}

    if (isClosed) return;

    emit(state.copyWith(isSpeaking: false));
  }

  String _stepExplanation(OnboardingStep step) {
    switch (step) {
      case OnboardingStep.welcome:
        return _strings.onboardingWelcomeMessage;
      case OnboardingStep.howToUse:
        return _strings.onboardingHowToUseMessage;
      case OnboardingStep.cameraPermission:
        return _strings.onboardingPermissionMessage;
    }
  }

  void _listenToTts() {
    _ttsStateSubscription = _ttsService.stateStream.listen((ttsState) {
      if (isClosed) return;

      final currentState = state;

      final isSpeaking = ttsState == TtsState.speaking;

      if (currentState.isSpeaking == isSpeaking) return;

      emit(currentState.copyWith(isSpeaking: isSpeaking));
    }, onError: (_) {});
  }

  @override
  Future<void> close() async {
    await _ttsStateSubscription?.cancel();
    await _ttsService.stop();
    return super.close();
  }
}
