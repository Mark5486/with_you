import 'package:equatable/equatable.dart';

import 'package:with_you/features/reader/domain/entities/reading.dart';

abstract class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}



class HistoryLoaded extends HistoryState {
  const HistoryLoaded({
    required this.readings,
    this.error,
    this.revision = 0,
  });

  final List<Reading> readings;

  final String? error;



  final int revision;

  bool get isEmpty => readings.isEmpty;

  HistoryLoaded copyWith({
    List<Reading>? readings,
    String? error,
    bool clearError = false,
    int? revision,
  }) {
    return HistoryLoaded(
      readings: readings ?? this.readings,
      error: clearError ? null : error ?? this.error,
      revision: revision ?? this.revision,
    );
  }

  @override
  List<Object?> get props => [readings, error, revision];
}


class HistoryError extends HistoryState {
  const HistoryError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
