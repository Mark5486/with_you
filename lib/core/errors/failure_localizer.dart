import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

String localizeFailure(FailureKind kind, AppLocalizations strings) {
  return switch (kind) {
    FailureKind.camera => strings.cameraFailed,
    FailureKind.cameraPermission => strings.cameraPermissionDenied,
    FailureKind.recognition => strings.recognitionFailed,
    FailureKind.recognitionTimeout => strings.recognitionTimedOut,
    FailureKind.noTextFound => strings.noTextFound,
    FailureKind.arabicVoiceUnavailable => strings.arabicVoiceUnavailable,
    FailureKind.englishVoiceUnavailable => strings.englishVoiceUnavailable,
    FailureKind.speech => strings.speechFailed,
    FailureKind.network => strings.networkFailed,
    FailureKind.cache => strings.storageFailed,
    FailureKind.readingNotFound => strings.readingNotFound,
    FailureKind.invalidReadingId => strings.invalidReadingId,
    FailureKind.emptyReading => strings.emptyReading,
    FailureKind.unknown => strings.unexpectedError,
  };
}
