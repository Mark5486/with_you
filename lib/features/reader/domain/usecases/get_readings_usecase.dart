import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reading.dart';
import '../repositories/reading_repository.dart';

class GetReadingsUseCase {
  final ReadingRepository repository;

  GetReadingsUseCase(this.repository);



  Future<Either<Failure, List<Reading>>> call({int? limit}) async {
    return await repository.getReadings(limit: limit ?? maxStoredReadings);
  }
}
