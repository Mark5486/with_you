import 'package:equatable/equatable.dart';






class ReadingSummary extends Equatable {
  const ReadingSummary({
    required this.id,
    required this.preview,
    required this.capturedAt,
    required this.wordCount,
  });

  final String id;

  final String preview;

  final DateTime capturedAt;

  final int wordCount;

  bool get isToday {
    final now = DateTime.now();

    return capturedAt.year == now.year &&
        capturedAt.month == now.month &&
        capturedAt.day == now.day;
  }

  @override
  List<Object?> get props => [id, preview, capturedAt, wordCount];
}
