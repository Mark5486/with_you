import 'package:dartz/dartz.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/capture_repository.dart';

class PickAndRecognizeUseCase {
  final CaptureRepository repository;

  PickAndRecognizeUseCase(this.repository);

  Future<Either<Failure, Reading?>> call() async {
    return repository.pickAndRecognize();
  }
}
