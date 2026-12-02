import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';
import 'package:with_you/features/reader/domain/usecases/get_readings_usecase.dart';

class MockReadingRepository extends Mock implements ReadingRepository {}

void main() {
  late MockReadingRepository mockRepository;
  late GetReadingsUseCase useCase;

  setUp(() {
    mockRepository = MockReadingRepository();
    useCase = GetReadingsUseCase(mockRepository);
  });

  group('GetReadingsUseCase', () {
    test('returns readings list from repository', () async {
      final readings = [_fakeReading('1'), _fakeReading('2')];

      when(
        () => mockRepository.getReadings(limit: 100),
      ).thenAnswer((_) async => Right(readings));

      final result = await useCase(limit: 100);

      expect(result, Right<Failure, List<Reading>>(readings));
    });

    test('uses the default stored-readings limit when limit is null', () async {
      when(
        () => mockRepository.getReadings(limit: 100),
      ).thenAnswer((_) async => const Right<Failure, List<Reading>>([]));

      final result = await useCase();

      expect(result, const Right<Failure, List<Reading>>([]));
      verify(() => mockRepository.getReadings(limit: 100)).called(1);
    });
  });
}

Reading _fakeReading(String id) {
  return Reading(
    id: id,
    text: 'نص $id',
    language: ReadingLanguage.arabic,
    capturedAt: DateTime(2024),
  );
}
