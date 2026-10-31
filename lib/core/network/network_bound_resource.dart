import 'package:dartz/dartz.dart';

import '../errors/failures.dart';

mixin SafeExecutor {
  Future<Either<Failure, T>> execute<T>({
    required Future<T> Function() action,
  }) async {
    try {
      return Right(await action());
    } on Failure catch (failure) {
      return Left(failure);
    } catch (error) {
      {
        return Left(UnknownFailure(error.toString()));
      }
    }
  }
}
