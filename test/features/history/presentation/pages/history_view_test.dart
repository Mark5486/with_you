import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/features/history/presentation/screen/view/history_view.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/features/reader/domain/usecases/delete_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_readings_usecase.dart';
import 'package:with_you/features/history/presentation/cubit/history_cubit.dart';

class MockGetReadingsUseCase extends Mock implements GetReadingsUseCase {}

class MockDeleteReadingUseCase extends Mock implements DeleteReadingUseCase {}

class FakeFailure extends Fake implements Failure {
  @override
  String get message => 'فشل الحذف';
}

void main() {
  late MockGetReadingsUseCase mockGetReadings;
  late MockDeleteReadingUseCase mockDeleteReading;

  setUp(() {
    mockGetReadings = MockGetReadingsUseCase();
    mockDeleteReading = MockDeleteReadingUseCase();
  });

  Future<void> pumpHistoryView(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<HistoryCubit>(
          create: (_) => HistoryCubit(mockGetReadings, mockDeleteReading),
          child: const HistoryView(),
        ),
      ),
    );
  }

  Reading fakeReading() {
    return Reading(
      id: 'test-1',
      text: 'نص تجريبي للتاريخ',
      language: ReadingLanguage.arabic,
      capturedAt: DateTime(2024, 1, 1),
    );
  }

  testWidgets('يعرض الشاشة الفاضية الودودة لما مفيش قراءات', (tester) async {
    when(() => mockGetReadings.call()).thenAnswer((_) async => const Right([]));

    await pumpHistoryView(tester);
    await tester.pumpAndSettle();

    expect(find.text('مفيش قراءات لسه'), findsOneWidget);
  });

  testWidgets('يعرض كروت القراءات لما فيه قراءات محفوظة', (tester) async {
    when(
      () => mockGetReadings.call(),
    ).thenAnswer((_) async => Right([fakeReading()]));

    await pumpHistoryView(tester);
    await tester.pumpAndSettle();

    expect(find.text('نص تجريبي للتاريخ'), findsOneWidget);
    expect(find.byIcon(Icons.auto_stories_outlined), findsNothing);
  });

  testWidgets('فشل الحذف بيظهر SnackBar والقايمة بتفضل ظاهرة', (tester) async {
    when(
      () => mockGetReadings.call(),
    ).thenAnswer((_) async => Right([fakeReading()]));
    when(
      () => mockDeleteReading.call(readingId: any(named: 'readingId')),
    ).thenAnswer((_) async => Left(FakeFailure()));

    await pumpHistoryView(tester);
    await tester.pumpAndSettle();


    await tester.drag(
      find.byKey(const ValueKey('reading_test-1_0')),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();


    expect(find.text('نص تجريبي للتاريخ'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('يعرض القايمة على شاشة عريضة من غير overflow', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    when(
      () => mockGetReadings.call(),
    ).thenAnswer((_) async => Right([fakeReading()]));

    await pumpHistoryView(tester);
    await tester.pumpAndSettle();

    expect(find.text('نص تجريبي للتاريخ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
