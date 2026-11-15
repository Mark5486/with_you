import 'package:dartz/dartz.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';

class GetReadingUseCase {
  final ReadingRepository repository;

  GetReadingUseCase(this.repository);

  Future<Either<Failure, Reading>> call({required String readingId}) async {
    if (readingId.trim().isEmpty) {
      return Left(CacheFailure('معرف القراءة غير صالح'));
    }

    return await repository.getReading(readingId);
  }
}
