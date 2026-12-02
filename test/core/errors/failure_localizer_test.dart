import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failure_localizer.dart';
import 'package:with_you/l10n/app_locales.dart';

void main() {
  final arabic = <FailureKind, String>{
    FailureKind.camera: localizationsForCode(null).cameraFailed,
    FailureKind.cameraPermission:
        localizationsForCode(null).cameraPermissionDenied,
    FailureKind.recognition: localizationsForCode(null).recognitionFailed,
    FailureKind.recognitionTimeout:
        localizationsForCode(null).recognitionTimedOut,
    FailureKind.noTextFound: localizationsForCode(null).noTextFound,
    FailureKind.arabicVoiceUnavailable:
        localizationsForCode(null).arabicVoiceUnavailable,
    FailureKind.englishVoiceUnavailable:
        localizationsForCode(null).englishVoiceUnavailable,
    FailureKind.speech: localizationsForCode(null).speechFailed,
    FailureKind.network: localizationsForCode(null).networkFailed,
    FailureKind.cache: localizationsForCode(null).storageFailed,
    FailureKind.readingNotFound: localizationsForCode(null).readingNotFound,
    FailureKind.invalidReadingId: localizationsForCode(null).invalidReadingId,
    FailureKind.emptyReading: localizationsForCode(null).emptyReading,
    FailureKind.unknown: localizationsForCode(null).unexpectedError,
  };

  test('every failure kind is localized in Arabic', () {
    for (final kind in FailureKind.values) {
      final message = localizeFailure(kind, localizationsForCode(null));

      expect(message.trim(), isNotEmpty, reason: kind.name);
      expect(message, arabic[kind], reason: kind.name);
    }
  });

  test('every failure kind is localized in English', () {
    final arabicMessages = arabic.values.toSet();

    for (final kind in FailureKind.values) {
      final message = localizeFailure(kind, localizationsForCode('en'));

      expect(message.trim(), isNotEmpty, reason: kind.name);
      expect(
        arabicMessages.contains(message),
        false,
        reason: '${kind.name} still returns an Arabic string in English',
      );
    }
  });

  test('the two voice failures name different voices in both languages', () {
    for (final strings in [
      localizationsForCode(null),
      localizationsForCode('en'),
    ]) {
      expect(
        localizeFailure(FailureKind.arabicVoiceUnavailable, strings),
        isNot(localizeFailure(FailureKind.englishVoiceUnavailable, strings)),
      );
    }
  });

  test('the English messages carry no Arabic characters', () {
    final arabicLetters = RegExp(r'[\u0600-\u06FF]');

    for (final kind in FailureKind.values) {
      expect(
        arabicLetters.hasMatch(
          localizeFailure(kind, localizationsForCode('en')),
        ),
        false,
        reason: kind.name,
      );
    }
  });
}
