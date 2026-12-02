import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/history/presentation/cubit/history_cubit.dart';
import 'package:with_you/features/history/presentation/cubit/history_state.dart';
import 'package:with_you/features/reader/domain/usecases/delete_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_readings_usecase.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class MockGetReadingsUseCase extends Mock implements GetReadingsUseCase {}

class MockDeleteReadingUseCase extends Mock implements DeleteReadingUseCase {}

void main() {
  late MockGetReadingsUseCase mockGetReadings;
  late MockDeleteReadingUseCase mockDelete;

  setUp(() {
    mockGetReadings = MockGetReadingsUseCase();
    mockDelete = MockDeleteReadingUseCase();
  });

  HistoryCubit buildCubit(AppLocalizations strings) =>
      HistoryCubit(mockGetReadings, mockDelete, strings: strings);

  test('a load failure is reported in the interface language', () async {
    when(
      () => mockGetReadings.call(),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.cache)));

    final cubit = buildCubit(localizationsForCode('en'));

    await Future<void>.delayed(Duration.zero);

    expect(
      (cubit.state as HistoryError).message,
      localizationsForCode('en').storageFailed,
    );

    await cubit.close();
  });

  test('a delete failure is reported in the interface language', () async {
    when(() => mockGetReadings.call()).thenAnswer((_) async => const Right([]));
    when(
      () => mockDelete.call(readingId: any(named: 'readingId')),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.cache)));

    final cubit = buildCubit(localizationsForCode('en'));

    await Future<void>.delayed(Duration.zero);

    await cubit.deleteReading('reading-1');

    expect(
      (cubit.state as HistoryLoaded).error,
      localizationsForCode('en').storageFailed,
    );

    await cubit.close();
  });
}
