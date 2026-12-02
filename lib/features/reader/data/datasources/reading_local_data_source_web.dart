import 'dart:convert';
import 'dart:js_interop';

import 'package:with_you/core/constants/local_storage_keys.dart';
import 'package:with_you/features/reader/data/model/reading_model.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart'
    show maxStoredReadings;
import 'package:with_you/features/reader/domain/utils/reading_retention.dart';

import 'reading_local_data_source.dart';

@JS('localStorage.getItem')
external JSString? _localStorageGetItem(JSString key);

@JS('localStorage.setItem')
external void _localStorageSetItem(JSString key, JSString value);

class ReadingLocalDataSourceImpl implements ReadingLocalDataSource {
  ReadingLocalDataSourceImpl();

  bool _opened = false;

  @override
  bool get isBoxOpen => _opened;

  @override
  Future<void> openBox() async {
    _opened = true;
  }

  @override
  Future<List<ReadingModel>> getReadings({
    int limit = maxStoredReadings,
  }) async {
    final readings = _readAll();

    return ReadingRetention.recentFirst(readings, limit: limit);
  }

  @override
  Future<ReadingModel?> getReading(String readingId) async {
    _validateReadingId(readingId);

    for (final reading in _readAll()) {
      if (reading.id == readingId) return reading;
    }

    return null;
  }

  @override
  Future<ReadingModel> saveReading(ReadingModel reading) async {
    final readings =
        _readAll()
          ..removeWhere((existing) => existing.id == reading.id)
          ..add(reading);

    _writeAll(ReadingRetention.recentFirst(readings));

    return reading;
  }

  @override
  Future<void> deleteReading(String readingId) async {
    _validateReadingId(readingId);

    final readings =
        _readAll()..removeWhere((reading) => reading.id == readingId);

    _writeAll(readings);
  }

  List<ReadingModel> _readAll() {
    final raw =
        _localStorageGetItem(LocalStorageKeys.readingsHistory.toJS)?.toDart;

    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! List) return [];

      final readings = <ReadingModel>[];

      for (final item in decoded) {
        if (item is! Map) continue;

        final reading = ReadingModel.fromMap(Map<String, dynamic>.from(item));

        if (reading.id.isEmpty || reading.text.isEmpty) continue;

        readings.add(reading);
      }

      return readings;
    } catch (_) {
      return [];
    }
  }

  void _writeAll(List<ReadingModel> readings) {
    _localStorageSetItem(
      LocalStorageKeys.readingsHistory.toJS,
      jsonEncode(readings.map((item) => item.toMap()).toList()).toJS,
    );
  }

  void _validateReadingId(String readingId) {
    if (readingId.trim().isEmpty) {
      throw ArgumentError.value(readingId, 'readingId', 'invalid reading id');
    }
  }
}
