import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reading_summary.dart';
import '../repositories/home_repository.dart';

class GetLastReadingUseCase {
  final HomeRepository repository;

  GetLastReadingUseCase(this.repository);

  Future<Either<Failure, ReadingSummary?>> call() async {
    return await repository.getLastReading();
  }
}
