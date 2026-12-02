import 'package:dartz/dartz.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';

class SaveReadingUseCase {
  final ReadingRepository repository;

  SaveReadingUseCase(this.repository);

  Future<Either<Failure, Reading>> call({required Reading reading}) async {
    if (reading.text.trim().isEmpty) {
      return const Left(Failure(FailureKind.emptyReading));
    }

    return repository.saveReading(reading);
  }
}
