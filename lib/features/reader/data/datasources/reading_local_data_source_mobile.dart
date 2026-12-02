import 'package:hive_flutter/hive_flutter.dart';

import 'package:with_you/core/constants/local_storage_keys.dart';
import 'package:with_you/features/reader/data/model/reading_model.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart'
    show maxStoredReadings;
import 'package:with_you/features/reader/domain/utils/reading_retention.dart';

import 'reading_local_data_source.dart';

class ReadingLocalDataSourceImpl implements ReadingLocalDataSource {
  ReadingLocalDataSourceImpl({Box<dynamic>? box}) : _box = box;

  Box<dynamic>? _box;

  Box<dynamic> get _safeBox {
    final box = _box;

    if (box == null || !box.isOpen) {
      throw StateError('history read before the local store was opened');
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

    return ReadingRetention.recentFirst(
      _entries(box).map((entry) => entry.value).toList(),
      limit: limit,
    );
  }

  @override
  Future<ReadingModel?> getReading(String readingId) async {
    _validateReadingId(readingId);

    final box = _safeBox;
    final raw = box.get(readingId);

    if (raw is! Map) return null;

    final reading = ReadingModel.fromMap(
      Map<String, dynamic>.from(raw),
      fallbackId: readingId,
    );

    if (reading.id.isEmpty || reading.text.isEmpty) return null;

    return reading;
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

  List<MapEntry<String, ReadingModel>> _entries(Box<dynamic> box) {
    final entries = <MapEntry<String, ReadingModel>>[];

    for (final entry in box.toMap().entries) {
      final raw = entry.value;

      if (raw is! Map) continue;

      final reading = ReadingModel.fromMap(
        Map<String, dynamic>.from(raw),
        fallbackId: entry.key.toString(),
      );

      if (reading.id.isEmpty || reading.text.isEmpty) continue;

      entries.add(MapEntry(entry.key.toString(), reading));
    }

    return entries;
  }

  Future<void> _pruneBeyondLimit() async {
    final box = _safeBox;

    if (box.length <= maxStoredReadings) return;

    final entries = _entries(box);

    final keptIds =
        ReadingRetention.select(
          entries.map((entry) => entry.value).toList(),
        ).map((reading) => reading.id).toSet();

    final keptKeys =
        entries
            .where((entry) => keptIds.contains(entry.value.id))
            .map((entry) => entry.key)
            .toSet();

    final staleKeys =
        box.keys
            .map((key) => key.toString())
            .where((key) => !keptKeys.contains(key))
            .toList();

    await box.deleteAll(staleKeys);
  }

  void _validateReadingId(String readingId) {
    if (readingId.trim().isEmpty) {
      throw ArgumentError.value(readingId, 'readingId', 'invalid reading id');
    }
  }
}
