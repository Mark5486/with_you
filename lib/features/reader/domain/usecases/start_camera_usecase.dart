import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/capture_repository.dart';

class StartCameraUseCase {
  const StartCameraUseCase(this._repository);

  final CaptureRepository _repository;

  Future<Either<Failure, bool>> call() async {
    return _repository.startCamera();
  }
}
