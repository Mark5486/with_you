import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/pasted_text/presentation/cubit/pasted_text_cubit.dart';
import 'package:with_you/features/pasted_text/presentation/cubit/pasted_text_state.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';

class MockSaveReadingUseCase extends Mock implements SaveReadingUseCase {}

class FakeReading extends Fake implements Reading {}

void main() {
  late MockSaveReadingUseCase mockSave;

  setUpAll(() => registerFallbackValue(FakeReading()));

  setUp(() {
    mockSave = MockSaveReadingUseCase();
  });

  PastedTextCubit buildCubit() => PastedTextCubit(mockSave);

  Reading savedReading(Reading input) => input;

  test(
    'empty text is rejected with a validation error and never saved',
    () async {
      final cubit = buildCubit();

      await cubit.submit(emptyErrorMessage: 'اكتب نص الأول');

      final state = cubit.state;
      expect(state, isA<PastedTextEditing>());
      expect((state as PastedTextEditing).validationError, 'اكتب نص الأول');
      verifyNever(() => mockSave.call(reading: any(named: 'reading')));
    },
  );

  test('valid text is saved and emits the saved reading id', () async {
    when(() => mockSave.call(reading: any(named: 'reading'))).thenAnswer(
      (invocation) async =>
          Right(savedReading(invocation.namedArguments[#reading] as Reading)),
    );

    final cubit = buildCubit()..updateText('  نص مكتوب بإيدي  ');

    await cubit.submit(emptyErrorMessage: 'اكتب نص الأول');

    expect(cubit.state, isA<PastedTextSaved>());

    final captured =
        verify(
              () => mockSave.call(reading: captureAny(named: 'reading')),
            ).captured.single
            as Reading;

    expect(captured.text, 'نص مكتوب بإيدي');
    expect(captured.language, ReadingLanguage.arabic);
  });

  test('save failure surfaces an error state', () async {
    when(
      () => mockSave.call(reading: any(named: 'reading')),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.cache)));

    final cubit = buildCubit()..updateText('نص');

    await cubit.submit(emptyErrorMessage: 'اكتب نص الأول');

    expect(cubit.state, isA<PastedTextError>());
  });

  test('a failed save can be retried without losing the text', () async {
    when(
      () => mockSave.call(reading: any(named: 'reading')),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.cache)));

    final cubit = buildCubit()..updateText('نص مهم');

    await cubit.submit(emptyErrorMessage: 'اكتب نص الأول');

    final error = cubit.state as PastedTextError;
    expect(error.text, 'نص مهم');

    when(() => mockSave.call(reading: any(named: 'reading'))).thenAnswer(
      (invocation) async =>
          Right(invocation.namedArguments[#reading] as Reading),
    );

    await cubit.submit(emptyErrorMessage: 'اكتب نص الأول');

    expect(cubit.state, isA<PastedTextSaved>());

    final captured =
        verify(
              () => mockSave.call(reading: captureAny(named: 'reading')),
            ).captured.last
            as Reading;

    expect(captured.text, 'نص مهم');
  });

  test('typing after a failed save keeps the new text', () async {
    when(
      () => mockSave.call(reading: any(named: 'reading')),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.cache)));

    final cubit = buildCubit()..updateText('نص أول');

    await cubit.submit(emptyErrorMessage: 'اكتب نص الأول');

    cubit.updateText('نص تاني');

    expect((cubit.state as PastedTextEditing).text, 'نص تاني');
  });
}
