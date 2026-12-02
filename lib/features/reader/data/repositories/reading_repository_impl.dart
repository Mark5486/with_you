import 'package:dartz/dartz.dart';

import 'package:with_you/core/errors/exceptions.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/core/utils/safe_executor.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';

import '../datasources/reading_local_data_source.dart';
import '../model/reading_model.dart';

class ReadingRepositoryImpl with SafeExecutor implements ReadingRepository {
  ReadingRepositoryImpl({required ReadingLocalDataSource localDataSource})
    : _localDataSource = localDataSource;

  final ReadingLocalDataSource _localDataSource;

  Future<void> _ensureBoxOpen() async {
    if (!_localDataSource.isBoxOpen) {
      await _localDataSource.openBox();
    }
  }

  ReadingModel _toModel(Reading reading) {
    return reading is ReadingModel
        ? reading
        : ReadingModel(
          id: reading.id,
          text: reading.text,
          language: reading.language,
          capturedAt: reading.capturedAt,
          isPinned: reading.isPinned,
        );
  }

  @override
  Future<Either<Failure, List<Reading>>> getReadings({
    int limit = maxStoredReadings,
  }) {
    return execute(
      action: () async {
        await _ensureBoxOpen();

        final models = await _localDataSource.getReadings(limit: limit);

        return models.map((model) => model.toEntity()).toList();
      },
    );
  }

  @override
  Future<Either<Failure, Reading>> getReading(String readingId) {
    return execute(
      action: () async {
        await _ensureBoxOpen();

        final model = await _localDataSource.getReading(readingId);

        if (model == null) {
          throw const ReadingNotFoundException();
        }

        return model.toEntity();
      },
    );
  }

  @override
  Future<Either<Failure, Reading>> saveReading(Reading reading) {
    return execute(
      action: () async {
        await _ensureBoxOpen();

        final model = _toModel(reading);

        return (await _localDataSource.saveReading(model)).toEntity();
      },
    );
  }

  @override
  Future<Either<Failure, void>> deleteReading(String readingId) {
    return execute(
      action: () async {
        await _ensureBoxOpen();

        await _localDataSource.deleteReading(readingId);
      },
    );
  }
}
