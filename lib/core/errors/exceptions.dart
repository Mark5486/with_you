import 'failure_kind.dart';

abstract class AppException implements Exception {
  const AppException(this.kind);

  final FailureKind kind;

  @override
  String toString() => '${runtimeType.toString()}(${kind.name})';
}

class CameraException extends AppException {
  const CameraException() : super(FailureKind.camera);
}

class PermissionException extends AppException {
  const PermissionException() : super(FailureKind.cameraPermission);
}

class RecognitionException extends AppException {
  const RecognitionException() : super(FailureKind.recognition);
}

class RecognitionTimeoutException extends AppException {
  const RecognitionTimeoutException() : super(FailureKind.recognitionTimeout);
}

class NoTextFoundException extends AppException {
  const NoTextFoundException() : super(FailureKind.noTextFound);
}

class VoiceUnavailableException extends AppException {
  const VoiceUnavailableException(String language)
    : super(
        language == 'ar'
            ? FailureKind.arabicVoiceUnavailable
            : FailureKind.englishVoiceUnavailable,
      );
}

class SpeechException extends AppException {
  const SpeechException() : super(FailureKind.speech);
}

class NetworkException extends AppException {
  const NetworkException() : super(FailureKind.network);
}

class CacheException extends AppException {
  const CacheException() : super(FailureKind.cache);
}

class ReadingNotFoundException extends AppException {
  const ReadingNotFoundException() : super(FailureKind.readingNotFound);
}
