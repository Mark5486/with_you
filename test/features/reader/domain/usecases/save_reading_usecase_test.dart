import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';

class MockReadingRepository extends Mock implements ReadingRepository {}

void main() {
  late MockReadingRepository mockRepository;
  late SaveReadingUseCase useCase;

  setUp(() {
    mockRepository = MockReadingRepository();
    useCase = SaveReadingUseCase(mockRepository);
  });

  group('SaveReadingUseCase', () {
    test('saves reading when text is not empty', () async {
      final reading = _fakeReading();

      when(
        () => mockRepository.saveReading(reading),
      ).thenAnswer((_) async => Right(reading));

      final result = await useCase(reading: reading);

      expect(result, Right<Failure, Reading>(reading));
    });

    test('rejects empty-text reading without calling repository', () async {
      final result = await useCase(reading: _fakeReading(text: '   '));

      expect(result.isLeft(), true);

      final failure = result.fold((f) => f, (_) => null);
      expect(failure, const Failure(FailureKind.emptyReading));
    });
  });
}

Reading _fakeReading({String text = 'نص تجريبي'}) {
  return Reading(
    id: 'test-1',
    text: text,
    language: ReadingLanguage.arabic,
    capturedAt: DateTime(2024),
  );
}
