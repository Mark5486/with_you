import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/safe_executor.dart';
import '../../../reader/domain/repositories/reading_repository.dart';
import '../../domain/entities/reading_summary.dart';
import '../../domain/repositories/home_repository.dart';

class HomeRepositoryImpl with SafeExecutor implements HomeRepository {
  HomeRepositoryImpl({required ReadingRepository readingRepository})
    : _readingRepository = readingRepository;

  final ReadingRepository _readingRepository;

  @override
  Future<Either<Failure, ReadingSummary?>> getLastReading() {
    return execute(
      action: () async {
        final result = await _readingRepository.getReadings(limit: 1);

        return result.fold(
          (failure) => throw failure,
          (readings) =>
              readings.isEmpty
                  ? null
                  : ReadingSummary(
                    id: readings.first.id,
                    preview: readings.first.preview,
                    capturedAt: readings.first.capturedAt,
                    wordCount: readings.first.wordCount,
                  ),
        );
      },
    );
  }
}
