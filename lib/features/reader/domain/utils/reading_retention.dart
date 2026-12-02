import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';

abstract final class ReadingRetention {
  static List<T> recentFirst<T extends Reading>(
    List<T> readings, {
    int limit = maxStoredReadings,
  }) {
    final sorted = List<T>.of(readings)
      ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));

    if (sorted.length <= limit) return sorted;

    return sorted.sublist(0, limit);
  }

  static List<T> select<T extends Reading>(
    List<T> readings, {
    int limit = maxStoredReadings,
  }) {
    final sorted = List<T>.of(readings)..sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;

      return b.capturedAt.compareTo(a.capturedAt);
    });

    if (sorted.length <= limit) return sorted;

    return sorted.sublist(0, limit);
  }
}
