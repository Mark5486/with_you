import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reading.dart';

const int maxStoredReadings = 100;

abstract class ReadingRepository {
  Future<Either<Failure, List<Reading>>> getReadings({int limit});

  Future<Either<Failure, Reading>> getReading(String readingId);

  Future<Either<Failure, Reading>> saveReading(Reading reading);

  Future<Either<Failure, void>> deleteReading(String readingId);
}
