import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/data/datasources/reading_local_data_source.dart';
import 'package:with_you/features/reader/data/model/reading_model.dart';
import 'package:with_you/features/reader/data/repositories/reading_repository_impl.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';

class MockReadingLocalDataSource extends Mock
    implements ReadingLocalDataSource {}

void main() {
  late MockReadingLocalDataSource mockDataSource;

  late ReadingRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      ReadingModel(
        id: 'fallback',
        text: 'fallback',
        language: ReadingLanguage.arabic,
        capturedAt: DateTime(2024),
      ),
    );
  });

  setUp(() {
    mockDataSource = MockReadingLocalDataSource();

    repository = ReadingRepositoryImpl(localDataSource: mockDataSource);
  });

  ReadingModel fakeModel() {
    return ReadingModel(
      id: 'test-1',
      text: 'نص تجريبي',
      language: ReadingLanguage.arabic,
      capturedAt: DateTime(2024),
    );
  }

  group('ReadingRepositoryImpl getReading', () {
    test('returns reading when datasource finds it', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(true);
      when(
        () => mockDataSource.getReading('test-1'),
      ).thenAnswer((_) async => fakeModel());

      final result = await repository.getReading('test-1');

      expect(result.isRight(), true);
    });

    test(
      'returns a readingNotFound failure when the reading is gone',
      () async {
        when(() => mockDataSource.isBoxOpen).thenReturn(true);
        when(
          () => mockDataSource.getReading('ghost'),
        ).thenAnswer((_) async => null);

        final result = await repository.getReading('ghost');

        expect(
          result,
          const Left<Failure, Reading>(Failure(FailureKind.readingNotFound)),
        );
      },
    );

    test('opens box first if closed (ensureBoxOpen)', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(false);
      when(() => mockDataSource.openBox()).thenAnswer((_) async {});
      when(
        () => mockDataSource.getReading('test-1'),
      ).thenAnswer((_) async => fakeModel());

      await repository.getReading('test-1');

      verify(() => mockDataSource.openBox()).called(1);
    });
  });

  group('ReadingRepositoryImpl getReadings', () {
    test('returns readings as entities', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(true);
      when(
        () => mockDataSource.getReadings(),
      ).thenAnswer((_) async => [fakeModel()]);

      final result = await repository.getReadings();

      expect(result.isRight(), true);

      result.fold((_) => fail('should have succeeded'), (readings) {
        expect(readings.length, 1);
        expect(readings.first, isA<Reading>());
      });
    });

    test('uses the stored-readings default limit', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(true);
      when(
        () => mockDataSource.getReadings(),
      ).thenAnswer((_) async => <ReadingModel>[]);

      await repository.getReadings();

      verify(() => mockDataSource.getReadings()).called(1);
    });
  });

  group('ReadingRepositoryImpl saveReading', () {
    test('stores the reading and returns the saved entity', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(true);
      when(() => mockDataSource.saveReading(any())).thenAnswer((
        invocation,
      ) async {
        return invocation.positionalArguments.first as ReadingModel;
      });

      final result = await repository.saveReading(fakeModel());

      expect(result.isRight(), true);

      result.fold((_) => fail('should have succeeded'), (saved) {
        expect(saved.id, 'test-1');
      });
    });
  });

  group('ReadingRepositoryImpl deleteReading', () {
    test('deletes the requested reading by id', () async {
      when(() => mockDataSource.isBoxOpen).thenReturn(true);
      when(
        () => mockDataSource.deleteReading('test-1'),
      ).thenAnswer((_) async {});

      await repository.deleteReading('test-1');

      verify(() => mockDataSource.deleteReading('test-1')).called(1);
    });
  });

  group('ReadingRepositoryImpl error handling', () {
    test(
      'datasource throws — repository catches and returns Failure',
      () async {
        when(() => mockDataSource.isBoxOpen).thenReturn(true);
        when(
          () => mockDataSource.getReading('test-1'),
        ).thenThrow(StateError('box closed'));

        final result = await repository.getReading('test-1');

        expect(
          result,
          const Left<Failure, Reading>(Failure(FailureKind.unknown)),
        );
      },
    );
  });
}
