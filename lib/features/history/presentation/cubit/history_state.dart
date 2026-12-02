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
    this.searchQuery = '',
    this.lastDeleted,
  });

  final List<Reading> readings;

  final String? error;

  final int revision;

  final String searchQuery;

  final Reading? lastDeleted;

  bool get isEmpty => readings.isEmpty;

  List<Reading> get visibleReadings {
    final query = searchQuery.trim().toLowerCase();

    final filtered =
        (query.isEmpty
              ? List<Reading>.of(readings)
              : readings
                  .where(
                    (reading) => reading.text.toLowerCase().contains(query),
                  )
                  .toList())
          ..sort((a, b) {
            if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;

            return b.capturedAt.compareTo(a.capturedAt);
          });

    return filtered;
  }

  HistoryLoaded copyWith({
    List<Reading>? readings,
    String? error,
    bool clearError = false,
    int? revision,
    String? searchQuery,
    Reading? lastDeleted,
    bool clearLastDeleted = false,
  }) {
    return HistoryLoaded(
      readings: readings ?? this.readings,
      error: clearError ? null : error ?? this.error,
      revision: revision ?? this.revision,
      searchQuery: searchQuery ?? this.searchQuery,
      lastDeleted: clearLastDeleted ? null : lastDeleted ?? this.lastDeleted,
    );
  }

  @override
  List<Object?> get props => [
    readings,
    error,
    revision,
    searchQuery,
    lastDeleted,
  ];
}

class HistoryError extends HistoryState {
  const HistoryError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
