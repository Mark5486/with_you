import 'package:dartz/dartz.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';

class CaptureAndRecognizeUseCase {
  final ReadingRepository repository;

  CaptureAndRecognizeUseCase(this.repository);

  Future<Either<Failure, Reading>> call() async {
    return await repository.captureAndRecognize();
  }
}
