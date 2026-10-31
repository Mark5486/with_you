import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/reading_repository.dart';

class ToggleTorchUseCase {
  const ToggleTorchUseCase(this._repository);

  final ReadingRepository _repository;


  Future<Either<Failure, bool>> call() async {
    return await _repository.toggleTorch();
  }
}
