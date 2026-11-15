import 'package:with_you/features/reader/data/model/reading_model.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart'
    show maxStoredReadings;

abstract class ReadingLocalDataSource {
  Future<void> openBox();

  Future<List<ReadingModel>> getReadings({int limit = maxStoredReadings});

  Future<ReadingModel?> getReading(String readingId);

  Future<ReadingModel> saveReading(ReadingModel reading);

  Future<void> deleteReading(String readingId);

  bool get isBoxOpen;
}
