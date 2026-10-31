import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/reading_summary.dart';

abstract class HomeRepository {
  Future<Either<Failure, ReadingSummary?>> getLastReading();
}
