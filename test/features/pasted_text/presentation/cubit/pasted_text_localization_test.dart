import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/pasted_text/presentation/cubit/pasted_text_cubit.dart';
import 'package:with_you/features/pasted_text/presentation/cubit/pasted_text_state.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';
import 'package:with_you/l10n/app_locales.dart';

class MockSaveReadingUseCase extends Mock implements SaveReadingUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      Reading(
        id: 'fallback',
        text: 'fallback',
        language: ReadingLanguage.arabic,
        capturedAt: DateTime(2026),
      ),
    );
  });

  test('a save failure is reported in the interface language', () async {
    final mockSave = MockSaveReadingUseCase();

    when(
      () => mockSave.call(reading: any(named: 'reading')),
    ).thenAnswer((_) async => const Left(Failure(FailureKind.cache)));

    final cubit = PastedTextCubit(mockSave, strings: localizationsForCode('en'))
      ..updateText('Some text to keep');

    await cubit.submit(
      emptyErrorMessage: localizationsForCode('en').pastedTextEmpty,
    );

    final state = cubit.state as PastedTextError;

    expect(state.message, localizationsForCode('en').storageFailed);
    expect(state.text, 'Some text to keep');

    await cubit.close();
  });
}
