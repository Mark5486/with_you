import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/home/domain/entities/reading_summary.dart';
import 'package:with_you/features/home/domain/usecases/get_last_reading_usecase.dart';
import 'package:with_you/features/home/presentation/cubit/home_cubit.dart';
import 'package:with_you/features/home/presentation/cubit/home_state.dart';
import 'package:with_you/l10n/app_locales.dart';

class MockGetLastReadingUseCase extends Mock implements GetLastReadingUseCase {}

void main() {
  late MockGetLastReadingUseCase mockGetLastReading;

  setUp(() {
    mockGetLastReading = MockGetLastReadingUseCase();
  });

  test('shows the last reading when the history has one', () async {
    when(() => mockGetLastReading.call()).thenAnswer(
      (_) async => Right(
        ReadingSummary(
          id: 'reading-1',
          preview: 'First captured text',
          capturedAt: DateTime(2026, 10, 17),
          wordCount: 3,
        ),
      ),
    );

    final cubit = HomeCubit(mockGetLastReading);

    await Future<void>.delayed(Duration.zero);

    final state = cubit.state as HomeLoaded;

    expect(state.lastReading?.id, 'reading-1');

    await cubit.close();
  });

  test('a load failure is reported in the interface language', () async {
    when(
      () => mockGetLastReading.call(),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.cache)));

    final cubit = HomeCubit(
      mockGetLastReading,
      strings: localizationsForCode('en'),
    );

    await Future<void>.delayed(Duration.zero);

    expect(
      (cubit.state as HomeError).message,
      localizationsForCode('en').storageFailed,
    );

    await cubit.close();
  });
}
