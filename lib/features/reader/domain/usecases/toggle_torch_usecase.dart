import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/capture_repository.dart';

class ToggleTorchUseCase {
  const ToggleTorchUseCase(this._repository);

  final CaptureRepository _repository;

  Future<Either<Failure, bool>> call() async {
    return _repository.toggleTorch();
  }
}
