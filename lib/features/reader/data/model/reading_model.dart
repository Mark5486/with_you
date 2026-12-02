import 'package:with_you/core/extensions/map_extensions.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';

class ReadingModel extends Reading {
  const ReadingModel({
    required super.id,
    required super.text,
    required super.language,
    required super.capturedAt,
    super.isPinned,
  });

  factory ReadingModel.fromMap(
    Map<String, dynamic> map, {
    String fallbackId = '',
  }) {
    final id = map.getString('id');

    return ReadingModel(
      id: id.isEmpty ? fallbackId : id,
      text: map.getString('text'),
      language: _languageFromMap(map.getString('language')),
      capturedAt: map.getDateTime('capturedAt') ?? DateTime.now(),
      isPinned: map.getBool('isPinned'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'language': _languageToString(language),
      'capturedAt': capturedAt.isoString,
      'isPinned': isPinned,
    };
  }

  Reading toEntity() {
    return Reading(
      id: id,
      text: text,
      language: language,
      capturedAt: capturedAt,
      isPinned: isPinned,
    );
  }

  static ReadingLanguage _languageFromMap(String value) {
    switch (value) {
      case 'arabic':
        return ReadingLanguage.arabic;
      case 'english':
        return ReadingLanguage.english;
      case 'mixed':
        return ReadingLanguage.mixed;
      default:
        return ReadingLanguage.arabic;
    }
  }

  static String _languageToString(ReadingLanguage language) {
    switch (language) {
      case ReadingLanguage.arabic:
        return 'arabic';
      case ReadingLanguage.english:
        return 'english';
      case ReadingLanguage.mixed:
        return 'mixed';
    }
  }
}
