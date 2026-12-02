import 'package:equatable/equatable.dart';

enum OnboardingStep { welcome, howToUse, cameraPermission }

class OnboardingState extends Equatable {
  const OnboardingState({
    this.step = OnboardingStep.welcome,
    this.isSpeaking = false,
    this.isFinishing = false,
    this.isFinished = false,
    this.error,
  });

  final OnboardingStep step;

  final bool isSpeaking;

  final bool isFinishing;

  final bool isFinished;

  final String? error;

  OnboardingState copyWith({
    OnboardingStep? step,
    bool? isSpeaking,
    bool? isFinishing,
    bool? isFinished,
    String? error,
    bool clearError = false,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      isFinishing: isFinishing ?? this.isFinishing,
      isFinished: isFinished ?? this.isFinished,
      error: clearError ? null : error ?? this.error,
    );
  }

  int get pageIndex {
    switch (step) {
      case OnboardingStep.welcome:
        return 0;
      case OnboardingStep.howToUse:
        return 1;
      case OnboardingStep.cameraPermission:
        return 2;
    }
  }

  bool get isLastStep => step == OnboardingStep.cameraPermission;

  @override
  List<Object?> get props => [step, isSpeaking, isFinishing, isFinished, error];
}
