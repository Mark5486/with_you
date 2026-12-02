import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/features/history/presentation/cubit/history_cubit.dart';
import 'package:with_you/features/history/presentation/cubit/history_state.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/usecases/delete_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_readings_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/toggle_pin_usecase.dart';

class MockGetReadingsUseCase extends Mock implements GetReadingsUseCase {}

class MockDeleteReadingUseCase extends Mock implements DeleteReadingUseCase {}

class MockTogglePinUseCase extends Mock implements TogglePinUseCase {}

void main() {
  late MockGetReadingsUseCase mockGetReadings;
  late MockDeleteReadingUseCase mockDelete;
  late MockTogglePinUseCase mockTogglePin;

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
    readingAt('c', 2, 'قراءة عن الطقس مرة تانية'),
  ];

  setUp(() {
    mockGetReadings = MockGetReadingsUseCase();
    mockDelete = MockDeleteReadingUseCase();
    mockTogglePin = MockTogglePinUseCase();

    when(
      () => mockGetReadings.call(limit: any(named: 'limit')),
    ).thenAnswer((_) async => Right(readings));
  });

  HistoryCubit buildCubit() => HistoryCubit(
    mockGetReadings,
    mockDelete,
    togglePinUseCase: mockTogglePin,
  );

  Future<HistoryLoaded> loadAndGet(HistoryCubit cubit) async {
    await Future<void>.delayed(Duration.zero);

    final state = cubit.state;
    expect(state, isA<HistoryLoaded>());
    return state as HistoryLoaded;
  }

  test('search filters readings by text content', () async {
    final cubit = buildCubit();
    await loadAndGet(cubit);

    cubit.updateSearchQuery('كشري');

    final state = cubit.state as HistoryLoaded;
    expect(state.visibleReadings.map((r) => r.id), ['b']);
  });

  test('empty search shows everything', () async {
    final cubit = buildCubit();
    final loaded = await loadAndGet(cubit);

    expect(loaded.visibleReadings.length, 3);
  });

  test('pinned readings come first even when older', () async {
    final pinnedOld = readingAt('p', 1, 'مهمة', pinned: true);

    when(
      () => mockGetReadings.call(limit: any(named: 'limit')),
    ).thenAnswer((_) async => Right([...readings, pinnedOld]));

    final cubit = buildCubit();
    final loaded = await loadAndGet(cubit);

    expect(loaded.visibleReadings.first.id, 'p');
  });

  test('togglePin updates the reading in place', () async {
    when(() => mockTogglePin.call(readingId: 'a')).thenAnswer(
      (_) async => Right(readingAt('a', 1, 'قراءة عن الطقس', pinned: true)),
    );

    final cubit = buildCubit();
    await loadAndGet(cubit);

    await cubit.togglePin('a');

    final state = cubit.state as HistoryLoaded;
    final updated = state.readings.firstWhere((r) => r.id == 'a');

    expect(updated.isPinned, true);
    expect(state.visibleReadings.first.id, 'a');
  });
}
