import 'package:camera/camera.dart' as camera;
import 'package:flutter/services.dart';

import 'exceptions.dart';

mixin CameraErrorHandler {
  Exception handleCameraException(Object error) {
    if (error is camera.CameraException) {
      return _handleCameraErrorCode(error);
    }

    return CameraException(error.toString());
  }

  AppException _handleCameraErrorCode(camera.CameraException error) {
    switch (error.code) {
      case 'CameraAccessDenied':
      case 'CameraAccessDeniedWithoutPrompt':
        return const PermissionException();

      default:
        return CameraException(error.description ?? 'تعذر تشغيل الكاميرا');
    }
  }
}

mixin RecognitionErrorHandler {
  Exception handleRecognitionException(Object error) {
    if (error is PlatformException) {
      return RecognitionException(
        error.message ?? 'حدث خطأ أثناء التعرف على النص',
      );
    }

    return RecognitionException(error.toString());
  }
}

mixin SpeechErrorHandler {
  Exception handleSpeechException(Object error) {
    if (error is PlatformException) {
      return SpeechException(error.message ?? 'حدث خطأ في محرك النطق');
    }

    return SpeechException(error.toString());
  }
}
