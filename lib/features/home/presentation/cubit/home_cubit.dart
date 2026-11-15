import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_last_reading_usecase.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getLastReadingUseCase) : super(HomeInitial()) {
    loadLastReading();
  }

  final GetLastReadingUseCase _getLastReadingUseCase;

  Future<void> loadLastReading() async {
    emit(HomeLoading());

    final result = await _getLastReadingUseCase();

    if (isClosed) return;

    result.fold(
      (failure) => emit(HomeError(failure.message)),
      (summary) => emit(HomeLoaded(lastReading: summary)),
    );
  }

  Future<void> refreshLastReading() async {
    final currentState = state;

    if (currentState is HomeLoading) return;

    await loadLastReading();
  }
}
