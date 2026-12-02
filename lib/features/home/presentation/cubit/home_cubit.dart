import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/errors/failure_localizer.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

import '../../domain/usecases/get_last_reading_usecase.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getLastReadingUseCase, {AppLocalizations? strings})
    : _strings = strings ?? localizationsForCode(null),
      super(HomeInitial()) {
    loadLastReading();
  }

  final GetLastReadingUseCase _getLastReadingUseCase;

  final AppLocalizations _strings;

  Future<void> loadLastReading() async {
    emit(HomeLoading());

    final result = await _getLastReadingUseCase();

    if (isClosed) return;

    result.fold(
      (failure) => emit(HomeError(localizeFailure(failure.kind, _strings))),
      (summary) => emit(HomeLoaded(lastReading: summary)),
    );
  }

  Future<void> refreshLastReading() async {
    final currentState = state;

    if (currentState is HomeLoading) return;

    await loadLastReading();
  }
}
