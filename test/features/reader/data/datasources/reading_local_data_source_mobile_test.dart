import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:with_you/core/constants/local_storage_keys.dart';
import 'package:with_you/features/reader/data/datasources/reading_local_data_source_mobile.dart';
import 'package:with_you/features/reader/data/model/reading_model.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ayn_hive_test');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  Future<ReadingLocalDataSourceImpl> openSource() async {
    final source = ReadingLocalDataSourceImpl();
    await source.openBox();
    return source;
  }

  ReadingModel model(String id, int day, {bool pinned = false}) {
    return ReadingModel(
      id: id,
      text: 'نص $id',
      language: ReadingLanguage.arabic,
      capturedAt: DateTime(2026, 1, day),
      isPinned: pinned,
    );
  }

  test('saves readings and returns them newest first', () async {
    final source = await openSource();

    await source.saveReading(model('a', 1));
    await source.saveReading(model('c', 3));
    await source.saveReading(model('b', 2));

    final readings = await source.getReadings();

    expect(readings.map((reading) => reading.id), ['c', 'b', 'a']);
  });

  test('reads a stored entry that has no id field using its box key', () async {
    final source = await openSource();

    final box = Hive.box<dynamic>(LocalStorageKeys.readingsHistory);

    await box.put('legacy-key', {
      'text': 'نص قديم',
      'language': 'arabic',
      'capturedAt': '2026-01-01T00:00:00.000',
    });

    final reading = await source.getReading('legacy-key');

    expect(reading?.id, 'legacy-key');
    expect(reading?.text, 'نص قديم');
  });

  test('ignores entries with no text', () async {
    final source = await openSource();

    final box = Hive.box<dynamic>(LocalStorageKeys.readingsHistory);

    await box.put('empty', {
      'id': 'empty',
      'text': '',
      'language': 'arabic',
      'capturedAt': '2026-01-01T00:00:00.000',
    });

    expect(await source.getReadings(), isEmpty);
  });

  test('pruning keeps pinned readings and drops the oldest unpinned', () async {
    final source = await openSource();

    await source.saveReading(model('pinned', 1, pinned: true));

    for (var day = 2; day <= 101; day++) {
      await source.saveReading(model('r$day', day));
    }

    final readings = await source.getReadings(limit: 1000);

    expect(readings.length, 100);
    expect(readings.any((reading) => reading.id == 'pinned'), true);
    expect(readings.any((reading) => reading.id == 'r2'), false);
  });

  test('deletes a reading by id', () async {
    final source = await openSource();

    await source.saveReading(model('a', 1));
    await source.deleteReading('a');

    expect(await source.getReadings(), isEmpty);
  });
}
