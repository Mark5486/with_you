import 'package:with_you/core/extensions/map_extensions.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';

class ReadingModel extends Reading {
  const ReadingModel({
    required super.id,
    required super.text,
    required super.language,
    required super.capturedAt,
  });

  factory ReadingModel.fromMap(Map<String, dynamic> map) {
    return ReadingModel(
      id: map.getString('id'),
      text: map.getString('text'),
      language: _languageFromMap(map.getString('language')),
      capturedAt: map.getDateTime('capturedAt') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'language': _languageToString(language),
      'capturedAt': capturedAt.isoString,
    };
  }

  Reading toEntity() {
    return Reading(
      id: id,
      text: text,
      language: language,
      capturedAt: capturedAt,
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
