import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/repositories/capture_repository.dart';
import 'package:with_you/features/reader/domain/usecases/pick_and_recognize_usecase.dart';

class MockCaptureRepository extends Mock implements CaptureRepository {}

void main() {
  late MockCaptureRepository repository;
  late PickAndRecognizeUseCase useCase;

  setUp(() {
    repository = MockCaptureRepository();
    useCase = PickAndRecognizeUseCase(repository);
  });

  test('delegates to the repository and returns its reading', () async {
    final reading = Reading(
      id: '1',
      text: 'text',
      capturedAt: DateTime(2026, 12, 2),
      language: ReadingLanguage.english,
    );

    when(
      () => repository.pickAndRecognize(),
    ).thenAnswer((_) async => Right(reading));

    expect(await useCase(), Right<Failure, Reading?>(reading));
    verify(() => repository.pickAndRecognize()).called(1);
  });

  test('passes a cancelled pick through as null', () async {
    when(
      () => repository.pickAndRecognize(),
    ).thenAnswer((_) async => const Right(null));

    expect(await useCase(), const Right<Failure, Reading?>(null));
  });

  test('passes a failure through', () async {
    when(
      () => repository.pickAndRecognize(),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.noTextFound)));

    expect(
      await useCase(),
      const Left<Failure, Reading?>(Failure(FailureKind.noTextFound)),
    );
  });
}
