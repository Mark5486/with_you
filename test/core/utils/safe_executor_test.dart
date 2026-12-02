import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/core/errors/exceptions.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/core/utils/safe_executor.dart';

class _Executor with SafeExecutor {
  Future<Either<Failure, String>> run(Future<String> Function() action) {
    return execute(action: action);
  }
}

void main() {
  final executor = _Executor();

  final cases = <AppException, FailureKind>{
    const CameraException(): FailureKind.camera,
    const PermissionException(): FailureKind.cameraPermission,
    const RecognitionException(): FailureKind.recognition,
    const RecognitionTimeoutException(): FailureKind.recognitionTimeout,
    const NoTextFoundException(): FailureKind.noTextFound,
    const VoiceUnavailableException('ar'): FailureKind.arabicVoiceUnavailable,
    const VoiceUnavailableException('en'): FailureKind.englishVoiceUnavailable,
    const SpeechException(): FailureKind.speech,
    const NetworkException(): FailureKind.network,
    const CacheException(): FailureKind.cache,
    const ReadingNotFoundException(): FailureKind.readingNotFound,
  };

  test('maps every app exception to its failure kind', () async {
    for (final entry in cases.entries) {
      final result = await executor.run(() async => throw entry.key);

      expect(
        result,
        Left<Failure, String>(Failure(entry.value)),
        reason: '${entry.key}',
      );
    }
  });

  test('maps an unexpected error to the unknown kind', () async {
    final result = await executor.run(() async => throw StateError('boom'));

    expect(result, const Left<Failure, String>(Failure(FailureKind.unknown)));
  });

  test('passes an already built failure through unchanged', () async {
    final result = await executor.run(
      () async => throw const Failure(FailureKind.cache),
    );

    expect(result, const Left<Failure, String>(Failure(FailureKind.cache)));
  });

  test('returns the action value on success', () async {
    final result = await executor.run(() async => 'done');

    expect(result, const Right<Failure, String>('done'));
  });
}
