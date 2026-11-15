

import 'package:hive_flutter/hive_flutter.dart';

import 'package:with_you/core/constants/local_storage_keys.dart';
import 'package:with_you/features/reader/data/model/reading_model.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart'
    show maxStoredReadings;

import 'reading_local_data_source.dart';

class ReadingLocalDataSourceImpl implements ReadingLocalDataSource {
  ReadingLocalDataSourceImpl({Box? box}) : _box = box;

  Box? _box;

  Box get _safeBox {
    final box = _box;

    if (box == null || !box.isOpen) {
      throw StateError('قراءة السجل قبل تهيئة المخزن المحلي');
    }

    return box;
  }

  @override
  bool get isBoxOpen => _box?.isOpen ?? false;

  @override
  Future<void> openBox() async {
    if (isBoxOpen) return;

    _box = await Hive.openBox(LocalStorageKeys.readingsHistory);
  }

  @override
  Future<List<ReadingModel>> getReadings({
    int limit = maxStoredReadings,
  }) async {
    final box = _safeBox;

    if (box.isEmpty) return [];

    final readings =
        box.values
            .cast<Map>()
            .map((map) => ReadingModel.fromMap(Map<String, dynamic>.from(map)))
            .where((reading) => reading.text.isNotEmpty)
            .toList();

    readings.sort((a, b) => b.capturedAt.compareTo(a.capturedAt));

    if (readings.length > limit) {
      return readings.sublist(0, limit);
    }

    return readings;
  }

  @override
  Future<ReadingModel?> getReading(String readingId) async {
    _validateReadingId(readingId);

    final box = _safeBox;
    final raw = box.get(readingId);

    if (raw is! Map) return null;

    return ReadingModel.fromMap(Map<String, dynamic>.from(raw));
  }

  @override
  Future<ReadingModel> saveReading(ReadingModel reading) async {
    final box = _safeBox;

    await box.put(reading.id, reading.toMap());

    await _pruneBeyondLimit();

    return reading;
  }

  @override
  Future<void> deleteReading(String readingId) async {
    _validateReadingId(readingId);

    final box = _safeBox;

    await box.delete(readingId);
  }


  Future<void> _pruneBeyondLimit() async {
    final box = _safeBox;

    if (box.length <= maxStoredReadings) return;

    final all =
        box.values
            .cast<Map>()
            .map((map) => ReadingModel.fromMap(Map<String, dynamic>.from(map)))
            .toList();

    all.sort((a, b) => b.capturedAt.compareTo(a.capturedAt));

    final keep =
        all.take(maxStoredReadings).map((reading) => reading.id).toSet();

    final staleKeys = box.keys.where((key) => !keep.contains(key)).toList();

    await box.deleteAll(staleKeys);
  }

  void _validateReadingId(String readingId) {
    if (readingId.trim().isEmpty) {
      throw ArgumentError.value(
        readingId,
        'readingId',
        'معرف القراءة غير صالح',
      );
    }
  }
}
