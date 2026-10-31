import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class CameraFailure extends Failure {
  const CameraFailure([super.message = 'تعذر تشغيل الكاميرا']);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'لم يتم منح إذن استخدام الكاميرا']);
}

class RecognitionFailure extends Failure {
  const RecognitionFailure([super.message = 'حدث خطأ أثناء التعرف على النص']);
}

class NoTextFoundFailure extends Failure {
  const NoTextFoundFailure([
    super.message = 'لم أجد أي نص واضح، حاول الاقتراب أكثر من الورقة',
  ]);
}

class SpeechFailure extends Failure {
  const SpeechFailure([super.message = 'حدث خطأ في محرك النطق']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'لا يوجد اتصال بالإنترنت']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'حدث خطأ في التخزين المحلي']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'حدث خطأ غير متوقع']);
}
