import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failure_localizer.dart';
import 'package:with_you/features/onboarding/domain/usecases/has_seen_onboarding_usecase.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit(this._hasSeenOnboardingUseCase, {AppLocalizations? strings})
    : _strings = strings ?? localizationsForCode(null),
      super(SplashInitial()) {
    decideDestination();
  }

  final HasSeenOnboardingUseCase _hasSeenOnboardingUseCase;

  final AppLocalizations _strings;

  static const _minimumSplashDuration = Duration(seconds: 2);

  Future<void> decideDestination() async {
    emit(SplashDeciding());

    await Future<void>.delayed(_minimumSplashDuration);

    if (isClosed) return;

    try {
      final hasSeenOnboarding = _hasSeenOnboardingUseCase();

      if (hasSeenOnboarding) {
        emit(SplashToHome());
      } else {
        emit(SplashToOnboarding());
      }
    } catch (error) {
      emit(SplashError(localizeFailure(FailureKind.unknown, _strings)));
    }
  }
}
