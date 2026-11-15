import 'package:equatable/equatable.dart';

enum ReadingLanguage { arabic, english, mixed }

class Reading extends Equatable {
  const Reading({
    required this.id,
    required this.text,
    required this.language,
    required this.capturedAt,
  });

  final String id;

  final String text;

  final ReadingLanguage language;

  final DateTime capturedAt;

  int get wordCount =>
      text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  String get preview {
    final normalized = text.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (normalized.length <= 60) return normalized;

    return '${normalized.substring(0, 60).trim()}…';
  }

  bool get isToday {
    final now = DateTime.now();

    return capturedAt.year == now.year &&
        capturedAt.month == now.month &&
        capturedAt.day == now.day;
  }

  @override
  List<Object?> get props => [id, text, language, capturedAt];
}
