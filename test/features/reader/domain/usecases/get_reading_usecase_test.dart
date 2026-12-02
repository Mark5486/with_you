import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';
import 'package:with_you/features/reader/domain/usecases/get_reading_usecase.dart';

class MockReadingRepository extends Mock implements ReadingRepository {}

void main() {
  late MockReadingRepository mockRepository;
  late GetReadingUseCase useCase;

  setUp(() {
    mockRepository = MockReadingRepository();
    useCase = GetReadingUseCase(mockRepository);
  });

  test('returns reading when id is valid', () async {
    final reading = Reading(
      id: 'test-1',
      text: 'أهلاً بالعالم',
      language: ReadingLanguage.arabic,
      capturedAt: DateTime(2024),
    );

    when(
      () => mockRepository.getReading('test-1'),
    ).thenAnswer((_) async => Right(reading));

    final result = await useCase(readingId: 'test-1');

    expect(result, Right<Failure, Reading>(reading));
  });

  test('rejects empty id without calling repository', () async {
    final result = await useCase(readingId: '');

    expect(result.isLeft(), true);

    final failure = result.fold((f) => f, (_) => null);
    expect(failure, const Failure(FailureKind.invalidReadingId));
  });
}
