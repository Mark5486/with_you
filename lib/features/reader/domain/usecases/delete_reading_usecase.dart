import 'package:dartz/dartz.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';

class DeleteReadingUseCase {
  final ReadingRepository repository;

  DeleteReadingUseCase(this.repository);

  Future<Either<Failure, void>> call({required String readingId}) async {
    if (readingId.trim().isEmpty) {
      return const Left(Failure(FailureKind.invalidReadingId));
    }

    return repository.deleteReading(readingId);
  }
}
