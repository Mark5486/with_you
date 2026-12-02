import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/history/presentation/cubit/history_cubit.dart';
import 'package:with_you/features/history/presentation/cubit/history_state.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/usecases/delete_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_readings_usecase.dart';
import 'package:with_you/l10n/app_locales.dart';

class MockGetReadingsUseCase extends Mock implements GetReadingsUseCase {}

class MockDeleteReadingUseCase extends Mock implements DeleteReadingUseCase {}

void main() {
  late MockGetReadingsUseCase mockGetReadingsUseCase;
  late MockDeleteReadingUseCase mockDeleteReadingUseCase;

  final testReadings = [
    Reading(
      id: 'reading-1',
      text: 'First captured text',
      capturedAt: DateTime(2026, 10, 17),
      language: ReadingLanguage.arabic,
    ),
    Reading(
      id: 'reading-2',
      text: 'Second captured text',
      capturedAt: DateTime(2026, 10, 16),
      language: ReadingLanguage.arabic,
    ),
  ];

  setUp(() {
    mockGetReadingsUseCase = MockGetReadingsUseCase();
    mockDeleteReadingUseCase = MockDeleteReadingUseCase();
  });

  HistoryCubit buildCubit() =>
      HistoryCubit(mockGetReadingsUseCase, mockDeleteReadingUseCase);

  group('HistoryCubit', () {
    test('loads history on creation', () async {
      when(
        () => mockGetReadingsUseCase.call(),
      ).thenAnswer((_) async => Right(testReadings));

      final cubit = buildCubit();

      await Future<void>.delayed(Duration.zero);

      expect(
        cubit.state,
        isA<HistoryLoaded>().having(
          (state) => state.readings,
          'readings',
          testReadings,
        ),
      );

      await cubit.close();
    });

    test('shows an error state when loading history fails', () async {
      when(
        () => mockGetReadingsUseCase.call(),
      ).thenAnswer((_) async => const Left(Failure(FailureKind.unknown)));

      final cubit = buildCubit();

      await Future<void>.delayed(Duration.zero);

      expect(
        cubit.state,
        isA<HistoryError>().having(
          (state) => state.message,
          'message',
          localizationsForCode(null).unexpectedError,
        ),
      );

      await cubit.close();
    });

    test(
      'deletes a reading optimistically and keeps the list without it',
      () async {
        when(
          () => mockGetReadingsUseCase.call(),
        ).thenAnswer((_) async => Right(testReadings));

        final cubit = buildCubit();

        await Future<void>.delayed(Duration.zero);

        when(
          () =>
              mockDeleteReadingUseCase.call(readingId: any(named: 'readingId')),
        ).thenAnswer((_) async => Right(null));

        await cubit.deleteReading('reading-1');

        expect(
          cubit.state,
          isA<HistoryLoaded>()
              .having((state) => state.readings, 'readings', [testReadings[1]])
              .having((state) => state.error, 'error', isNull),
        );
        verify(
          () => mockDeleteReadingUseCase.call(readingId: 'reading-1'),
        ).called(1);

        await cubit.close();
      },
    );

    test(
      'keeps the list visible and reports the error when deleting fails',
      () async {
        when(
          () => mockGetReadingsUseCase.call(),
        ).thenAnswer((_) async => Right(testReadings));

        final cubit = buildCubit();

        await Future<void>.delayed(Duration.zero);

        when(
          () =>
              mockDeleteReadingUseCase.call(readingId: any(named: 'readingId')),
        ).thenAnswer((_) async => const Left(Failure(FailureKind.unknown)));

        await cubit.deleteReading('reading-1');

        final state = cubit.state;
        expect(state, isA<HistoryLoaded>());
        expect((state as HistoryLoaded).readings, testReadings);
        expect(state.error, localizationsForCode(null).unexpectedError);

        expect(state.revision, 1);

        await cubit.close();
      },
    );
  });
}
