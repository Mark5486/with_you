import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/reading_repository.dart';

class StartCameraUseCase {
  const StartCameraUseCase(this._repository);

  final ReadingRepository _repository;


  Future<Either<Failure, bool>> call() async {
    return await _repository.startCamera();
  }
}
