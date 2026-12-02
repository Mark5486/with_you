import 'package:flutter/widgets.dart';

import 'package:with_you/core/entities/reading_language.dart';

abstract final class ReadingLanguageDetector {
  static final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');
  static final RegExp _latin = RegExp(r'[a-zA-Z]');

  static ReadingLanguage detect(String text) {
    final arabicCount = _arabic.allMatches(text).length;
    final latinCount = _latin.allMatches(text).length;

    if (arabicCount == 0 && latinCount == 0) return ReadingLanguage.mixed;
    if (arabicCount == 0) return ReadingLanguage.english;
    if (latinCount == 0) return ReadingLanguage.arabic;
    return ReadingLanguage.mixed;
  }

  static TextDirection resolveDirection(
    ReadingLanguage language, {
    TextDirection fallback = TextDirection.ltr,
  }) {
    switch (language) {
      case ReadingLanguage.arabic:
        return TextDirection.rtl;
      case ReadingLanguage.english:
        return TextDirection.ltr;
      case ReadingLanguage.mixed:
        return fallback;
    }
  }
}
