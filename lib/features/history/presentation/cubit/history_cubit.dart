import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/features/history/presentation/cubit/history_state.dart';

import 'package:with_you/features/reader/domain/usecases/delete_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_readings_usecase.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._getReadingsUseCase, this._deleteReadingUseCase)
    : super(HistoryInitial()) {
    loadHistory();
  }

  final GetReadingsUseCase _getReadingsUseCase;
  final DeleteReadingUseCase _deleteReadingUseCase;

  Future<void> loadHistory() async {
    emit(HistoryLoading());

    final result = await _getReadingsUseCase();

    if (isClosed) return;

    result.fold(
      (failure) => emit(HistoryError(failure.message)),
      (readings) => emit(HistoryLoaded(readings: readings)),
    );
  }



  Future<void> deleteReading(String readingId) async {
    final currentState = state;

    if (currentState is! HistoryLoaded) return;

    final optimistic =
        currentState.readings
            .where((reading) => reading.id != readingId)
            .toList();

    emit(currentState.copyWith(readings: optimistic, clearError: true));

    final result = await _deleteReadingUseCase(readingId: readingId);

    if (isClosed) return;

    result.fold(
      (failure) {

        emit(
          HistoryLoaded(
            readings: currentState.readings,
            error: failure.message,
            revision: currentState.revision + 1,
          ),
        );
      },
      (_) {

      },
    );
  }

  Future<void> refresh() async {
    if (state is HistoryLoading) return;

    await loadHistory();
  }
}
