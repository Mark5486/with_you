import 'package:dartz/dartz.dart';

import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';

class TogglePinUseCase {
  const TogglePinUseCase(this._repository);

  final ReadingRepository _repository;

  Future<Either<Failure, Reading>> call({required String readingId}) async {
    final result = await _repository.getReading(readingId);

    return result.fold(Left.new, (reading) {
      return _repository.saveReading(
        reading.copyWith(isPinned: !reading.isPinned),
      );
    });
  }
}
