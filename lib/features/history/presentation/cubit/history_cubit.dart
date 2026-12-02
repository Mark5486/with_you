import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/errors/failure_localizer.dart';
import 'package:with_you/features/history/presentation/cubit/history_state.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/usecases/delete_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_readings_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/toggle_pin_usecase.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(
    this._getReadingsUseCase,
    this._deleteReadingUseCase, {
    TogglePinUseCase? togglePinUseCase,
    SaveReadingUseCase? restoreReadingUseCase,
    AppLocalizations? strings,
  }) : _togglePinUseCase = togglePinUseCase,
       _restoreReadingUseCase = restoreReadingUseCase,
       _strings = strings ?? localizationsForCode(null),
       super(HistoryInitial()) {
    loadHistory();
  }

  final GetReadingsUseCase _getReadingsUseCase;
  final DeleteReadingUseCase _deleteReadingUseCase;
  final TogglePinUseCase? _togglePinUseCase;
  final SaveReadingUseCase? _restoreReadingUseCase;

  final AppLocalizations _strings;

  Future<void> loadHistory() async {
    emit(HistoryLoading());

    final result = await _getReadingsUseCase();

    if (isClosed) return;

    result.fold(
      (failure) => emit(HistoryError(localizeFailure(failure.kind, _strings))),
      (readings) => emit(HistoryLoaded(readings: readings)),
    );
  }

  void updateSearchQuery(String query) {
    final currentState = state;

    if (currentState is! HistoryLoaded) return;

    emit(currentState.copyWith(searchQuery: query));
  }

  Future<void> togglePin(String readingId) async {
    final currentState = state;

    final useCase = _togglePinUseCase;

    if (currentState is! HistoryLoaded || useCase == null) return;

    final result = await useCase(readingId: readingId);

    if (isClosed) return;

    final latest = state;

    if (latest is! HistoryLoaded) return;

    result.fold(
      (failure) => emit(
        latest.copyWith(
          error: localizeFailure(failure.kind, _strings),
          revision: latest.revision + 1,
        ),
      ),
      (updated) {
        final readings =
            latest.readings
                .map((reading) => reading.id == readingId ? updated : reading)
                .toList();

        emit(latest.copyWith(readings: readings, clearError: true));
      },
    );
  }

  Future<void> deleteReading(String readingId) async {
    final currentState = state;

    if (currentState is! HistoryLoaded) return;

    final removed = _findById(currentState.readings, readingId);

    final optimistic =
        currentState.readings
            .where((reading) => reading.id != readingId)
            .toList();

    emit(
      currentState.copyWith(
        readings: optimistic,
        clearError: true,
        lastDeleted: removed,
      ),
    );

    final result = await _deleteReadingUseCase(readingId: readingId);

    if (isClosed) return;

    final latest = state;

    if (latest is! HistoryLoaded) return;

    result.fold(
      (failure) => emit(
        latest.copyWith(
          readings: currentState.readings,
          error: localizeFailure(failure.kind, _strings),
          revision: latest.revision + 1,
          clearLastDeleted: true,
        ),
      ),
      (_) {},
    );
  }

  Future<void> undoDelete() async {
    final currentState = state;

    if (currentState is! HistoryLoaded) return;

    final deleted = currentState.lastDeleted;
    final useCase = _restoreReadingUseCase;

    if (deleted == null || useCase == null) return;

    final result = await useCase(reading: deleted);

    if (isClosed) return;

    final latest = state;

    if (latest is! HistoryLoaded) return;

    result.fold(
      (failure) => emit(
        latest.copyWith(
          error: localizeFailure(failure.kind, _strings),
          revision: latest.revision + 1,
          clearLastDeleted: true,
        ),
      ),
      (restored) {
        final readings = [
          ...latest.readings.where((reading) => reading.id != restored.id),
          restored,
        ];

        emit(
          latest.copyWith(
            readings: readings,
            revision: latest.revision + 1,
            clearLastDeleted: true,
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> refresh() async {
    if (state is HistoryLoading) return;

    await loadHistory();
  }

  Reading? _findById(List<Reading> readings, String readingId) {
    for (final reading in readings) {
      if (reading.id == readingId) return reading;
    }

    return null;
  }
}
