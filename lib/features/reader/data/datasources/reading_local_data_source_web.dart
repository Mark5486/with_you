



import 'dart:convert';
import 'dart:js_interop';

import 'package:with_you/core/constants/local_storage_keys.dart';
import 'package:with_you/features/reader/data/model/reading_model.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart'
    show maxStoredReadings;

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
    final raw =
        _localStorageGetItem(LocalStorageKeys.readingsHistory.toJS)?.toDart;

    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! List) return [];

      final readings =
          decoded
              .map(
                (item) => ReadingModel.fromMap(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .where((reading) => reading.text.isNotEmpty)
              .toList();

      readings.sort((a, b) => b.capturedAt.compareTo(a.capturedAt));

      if (readings.length > limit) {
        return readings.sublist(0, limit);
      }

      return readings;
    } catch (_) {
      return [];
    }
  }

  @override
  Future<ReadingModel?> getReading(String readingId) async {
    _validateReadingId(readingId);

    final readings = await getReadings(limit: 999999);

    try {
      return readings.firstWhere((reading) => reading.id == readingId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<ReadingModel> saveReading(ReadingModel reading) async {
    final readings = await getReadings(limit: 999999);

    readings.removeWhere((existing) => existing.id == reading.id);

    readings.insert(0, reading);


    final pruned = readings.length > maxStoredReadings
        ? readings.sublist(0, maxStoredReadings)
        : readings;

    _localStorageSetItem(
      LocalStorageKeys.readingsHistory.toJS,
      jsonEncode(pruned.map((item) => item.toMap()).toList()).toJS,
    );

    return reading;
  }

  @override
  Future<void> deleteReading(String readingId) async {
    _validateReadingId(readingId);

    final readings = await getReadings(limit: 999999);

    readings.removeWhere((reading) => reading.id == readingId);
    _localStorageSetItem(
      LocalStorageKeys.readingsHistory.toJS,
      jsonEncode(readings.map((item) => item.toMap()).toList()).toJS,
    );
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
