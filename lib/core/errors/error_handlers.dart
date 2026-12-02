import 'package:camera/camera.dart' as camera;

import 'exceptions.dart';

mixin CameraErrorHandler {
  AppException handleCameraException(Object error) {
    if (error is camera.CameraException) {
      switch (error.code) {
        case 'CameraAccessDenied':
        case 'CameraAccessDeniedWithoutPrompt':
          return const PermissionException();
        default:
          return const CameraException();
      }
    }

    return const CameraException();
  }
}

mixin RecognitionErrorHandler {
  AppException handleRecognitionException(Object error) {
    if (error is RecognitionTimeoutException) return error;

    return const RecognitionException();
  }
}

mixin SpeechErrorHandler {
  AppException handleSpeechException(Object error) {
    if (error is VoiceUnavailableException) return error;

    return const SpeechException();
  }
}
