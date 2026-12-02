import 'package:dartz/dartz.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/capture_repository.dart';

class CaptureAndRecognizeUseCase {
  final CaptureRepository repository;

  CaptureAndRecognizeUseCase(this.repository);

  Future<Either<Failure, Reading>> call() async {
    return repository.captureAndRecognize();
  }
}
