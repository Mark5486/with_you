import 'package:equatable/equatable.dart';

import 'package:with_you/core/entities/reading_language.dart';

export 'package:with_you/core/entities/reading_language.dart';

class Reading extends Equatable {
  const Reading({
    required this.id,
    required this.text,
    required this.language,
    required this.capturedAt,
    this.isPinned = false,
  });

  final String id;

  final String text;

  final ReadingLanguage language;

  final DateTime capturedAt;

  final bool isPinned;

  int get wordCount =>
      text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  String get preview {
    final normalized = text.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (normalized.runes.length <= 60) return normalized;

    return '${String.fromCharCodes(normalized.runes.take(60))}…';
  }

  bool get isToday {
    final now = DateTime.now();

    return capturedAt.year == now.year &&
        capturedAt.month == now.month &&
        capturedAt.day == now.day;
  }

  Reading copyWith({
    String? id,
    String? text,
    ReadingLanguage? language,
    DateTime? capturedAt,
    bool? isPinned,
  }) {
    return Reading(
      id: id ?? this.id,
      text: text ?? this.text,
      language: language ?? this.language,
      capturedAt: capturedAt ?? this.capturedAt,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  @override
  List<Object?> get props => [id, text, language, capturedAt, isPinned];
}
