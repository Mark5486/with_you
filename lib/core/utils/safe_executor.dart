import 'package:dartz/dartz.dart';

import 'package:with_you/core/errors/exceptions.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';

mixin SafeExecutor {
  Future<Either<Failure, T>> execute<T>({
    required Future<T> Function() action,
  }) async {
    try {
      return Right(await action());
    } on AppException catch (exception) {
      return Left(Failure(exception.kind));
    } on Failure catch (failure) {
      return Left(failure);
    } catch (_) {
      return Left(const Failure(FailureKind.unknown));
    }
  }
}
