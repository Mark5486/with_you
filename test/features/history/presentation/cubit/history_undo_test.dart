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
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/toggle_pin_usecase.dart';
import 'package:with_you/l10n/app_locales.dart';

class MockGetReadingsUseCase extends Mock implements GetReadingsUseCase {}

class MockDeleteReadingUseCase extends Mock implements DeleteReadingUseCase {}

class MockTogglePinUseCase extends Mock implements TogglePinUseCase {}

class MockSaveReadingUseCase extends Mock implements SaveReadingUseCase {}

class FakeReading extends Fake implements Reading {}

void main() {
  late MockGetReadingsUseCase mockGetReadings;
  late MockDeleteReadingUseCase mockDelete;
  late MockTogglePinUseCase mockTogglePin;
  late MockSaveReadingUseCase mockSave;

  setUpAll(() => registerFallbackValue(FakeReading()));

  Reading readingAt(String id, int day, String text, {bool pinned = false}) {
    return Reading(
      id: id,
      text: text,
      language: ReadingLanguage.arabic,
      capturedAt: DateTime(2026, 1, day),
      isPinned: pinned,
    );
  }

  final readings = [
    readingAt('a', 1, 'قراءة عن الطقس'),
    readingAt('b', 3, 'وصفة كشري بالتفصيل'),
  ];

  setUp(() {
    mockGetReadings = MockGetReadingsUseCase();
    mockDelete = MockDeleteReadingUseCase();
    mockTogglePin = MockTogglePinUseCase();
    mockSave = MockSaveReadingUseCase();

    when(
      () => mockGetReadings.call(limit: any(named: 'limit')),
    ).thenAnswer((_) async => Right(readings));
  });

  HistoryCubit buildCubit() => HistoryCubit(
    mockGetReadings,
    mockDelete,
    togglePinUseCase: mockTogglePin,
    restoreReadingUseCase: mockSave,
  );

  Future<HistoryCubit> loadedCubit() async {
    final cubit = buildCubit();
    await Future<void>.delayed(Duration.zero);
    return cubit;
  }

  test('a deleted reading is kept as the undo candidate', () async {
    when(
      () => mockDelete.call(readingId: any(named: 'readingId')),
    ).thenAnswer((_) async => const Right(null));

    final cubit = await loadedCubit();

    await cubit.deleteReading('a');

    final state = cubit.state as HistoryLoaded;

    expect(state.readings.map((reading) => reading.id), ['b']);
    expect(state.lastDeleted?.id, 'a');

    await cubit.close();
  });

  test('undo puts the deleted reading back in the list', () async {
    when(
      () => mockDelete.call(readingId: any(named: 'readingId')),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => mockSave.call(reading: any(named: 'reading')),
    ).thenAnswer((_) async => Right(readings[0]));

    final cubit = await loadedCubit();

    await cubit.deleteReading('a');
    await cubit.undoDelete();

    final state = cubit.state as HistoryLoaded;

    expect(state.readings.map((reading) => reading.id).toSet(), {'a', 'b'});
    expect(state.lastDeleted, isNull);
    expect(state.error, isNull);
    verify(() => mockSave.call(reading: readings[0])).called(1);

    await cubit.close();
  });

  test('undo is a no-op when nothing was deleted', () async {
    final cubit = await loadedCubit();

    await cubit.undoDelete();

    expect((cubit.state as HistoryLoaded).readings.length, 2);
    verifyNever(() => mockSave.call(reading: any(named: 'reading')));

    await cubit.close();
  });

  test('a failed undo reports the error and clears the undo offer', () async {
    when(
      () => mockDelete.call(readingId: any(named: 'readingId')),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => mockSave.call(reading: any(named: 'reading')),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.unknown)));

    final cubit = await loadedCubit();

    await cubit.deleteReading('a');
    await cubit.undoDelete();

    final state = cubit.state as HistoryLoaded;

    expect(state.readings.map((reading) => reading.id), ['b']);
    expect(state.error, localizationsForCode(null).unexpectedError);
    expect(state.lastDeleted, isNull);

    await cubit.close();
  });

  test('a failed delete clears the undo offer and restores the list', () async {
    when(
      () => mockDelete.call(readingId: any(named: 'readingId')),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.unknown)));

    final cubit = await loadedCubit();

    await cubit.deleteReading('a');

    final state = cubit.state as HistoryLoaded;

    expect(state.readings.length, 2);
    expect(state.lastDeleted, isNull);

    await cubit.close();
  });

  test('pinning keeps a search typed while the save was in flight', () async {
    final pinned = readingAt('a', 1, 'قراءة عن الطقس', pinned: true);

    late HistoryCubit cubit;

    when(() => mockTogglePin.call(readingId: 'a')).thenAnswer((_) async {
      cubit.updateSearchQuery('كشري');
      return Right(pinned);
    });

    cubit = await loadedCubit();

    await cubit.togglePin('a');

    final state = cubit.state as HistoryLoaded;

    expect(state.searchQuery, 'كشري');
    expect(state.readings.firstWhere((r) => r.id == 'a').isPinned, true);

    await cubit.close();
  });
}
