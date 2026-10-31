abstract class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}

class CameraException extends AppException {
  const CameraException([super.message = 'تعذر تشغيل الكاميرا']);
}

class PermissionException extends AppException {
  const PermissionException([
    super.message = 'لم يتم منح إذن استخدام الكاميرا',
  ]);
}

class RecognitionException extends AppException {
  const RecognitionException([super.message = 'حدث خطأ أثناء التعرف على النص']);
}

class NoTextFoundException extends AppException {
  const NoTextFoundException([
    super.message = 'لم أجد أي نص واضح، حاول الاقتراب أكثر من الورقة',
  ]);
}

class SpeechException extends AppException {
  const SpeechException([super.message = 'حدث خطأ في محرك النطق']);
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'لا يوجد اتصال بالإنترنت']);
}

class CacheException extends AppException {
  const CacheException([super.message = 'حدث خطأ في التخزين المحلي']);
}
