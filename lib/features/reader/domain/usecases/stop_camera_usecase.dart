import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/capture_repository.dart';

class StopCameraUseCase {
  const StopCameraUseCase(this._repository);

  final CaptureRepository _repository;

  Future<Either<Failure, void>> call() async {
    return _repository.releaseCamera();
  }
}
