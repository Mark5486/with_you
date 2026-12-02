import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reading.dart';

abstract class CaptureRepository {
  Future<Either<Failure, bool>> startCamera();

  Future<Either<Failure, void>> releaseCamera();

  Future<Either<Failure, bool>> toggleTorch();

  Future<Either<Failure, Reading>> captureAndRecognize();

  Future<Either<Failure, Reading?>> pickAndRecognize();
}
