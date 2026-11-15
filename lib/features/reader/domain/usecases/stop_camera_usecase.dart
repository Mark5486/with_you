import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/reading_repository.dart';

class StopCameraUseCase {
  const StopCameraUseCase(this._repository);

  final ReadingRepository _repository;

  Future<Either<Failure, void>> call() async {
    return await _repository.releaseCamera();
  }
}
