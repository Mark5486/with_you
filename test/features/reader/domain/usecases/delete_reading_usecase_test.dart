import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';
import 'package:with_you/features/reader/domain/usecases/delete_reading_usecase.dart';

class MockReadingRepository extends Mock implements ReadingRepository {}

void main() {
  late MockReadingRepository mockRepository;
  late DeleteReadingUseCase useCase;

  setUp(() {
    mockRepository = MockReadingRepository();
    useCase = DeleteReadingUseCase(mockRepository);
  });

  group('DeleteReadingUseCase', () {
    test('deletes reading when id is valid', () async {
      when(
        () => mockRepository.deleteReading('test-1'),
      ).thenAnswer((_) async => const Right(null));

      final result = await useCase(readingId: 'test-1');

      expect(result, const Right<Failure, void>(null));
      verify(() => mockRepository.deleteReading('test-1')).called(1);
    });

    test('rejects empty id without calling repository', () async {
      final result = await useCase(readingId: '');

      expect(result.isLeft(), true);

      final failure = result.fold((f) => f, (_) => null);
      expect(failure, const Failure(FailureKind.invalidReadingId));
      verifyNever(() => mockRepository.deleteReading(any()));
    });
  });
}
