import 'package:dartz/dartz.dart';
import 'package:with_you/core/errors/exceptions.dart';
import 'package:with_you/core/errors/failures.dart';

mixin SafeExecutor {
  Future<Either<Failure, T>> execute<T>({
    required Future<T> Function() action,
  }) async {
    try {
      return Right(await action());
    } on AppException catch (exception) {
      return Left(_toFailure(exception));
    } on Failure catch (failure) {
      return Left(failure);
    } catch (error) {
      return Left(UnknownFailure(error.toString()));
    }
  }

  Failure _toFailure(AppException exception) {
    if (exception is CameraException) return CameraFailure(exception.message);
    if (exception is PermissionException) {
      return PermissionFailure(exception.message);
    }
    if (exception is RecognitionException) {
      return RecognitionFailure(exception.message);
    }
    if (exception is NoTextFoundException) {
      return NoTextFoundFailure(exception.message);
    }
    if (exception is SpeechException) return SpeechFailure(exception.message);
    if (exception is NetworkException) return NetworkFailure(exception.message);
    if (exception is CacheException) return CacheFailure(exception.message);

    return UnknownFailure(exception.message);
  }
}
