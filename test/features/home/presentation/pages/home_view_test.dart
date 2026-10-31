import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/features/home/domain/entities/reading_summary.dart';
import 'package:with_you/features/home/domain/usecases/get_last_reading_usecase.dart';
import 'package:with_you/features/home/presentation/cubit/home_cubit.dart';
import 'package:with_you/features/home/presentation/screen/view/home_screen.dart';

class MockGetLastReadingUseCase extends Mock implements GetLastReadingUseCase {}

void main() {
  late MockGetLastReadingUseCase mockGetLastReading;

  setUp(() {
    mockGetLastReading = MockGetLastReadingUseCase();
  });

  Future<void> pumpHomeView(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<HomeCubit>(
          create: (_) => HomeCubit(mockGetLastReading),
          child: const HomeView(),
        ),
      ),
    );
  }

  testWidgets('يعرض زرار اقرألي الضخم', (tester) async {
    when(
      () => mockGetLastReading.call(),
    ).thenAnswer((_) async => const Right(null));

    await pumpHomeView(tester);
    await tester.pumpAndSettle();

    expect(find.text('اقرألي'), findsOneWidget);
  });

  testWidgets('يعرض الهينت لما مفيش قراءات محفوظة', (tester) async {
    when(
      () => mockGetLastReading.call(),
    ).thenAnswer((_) async => const Right(null));

    await pumpHomeView(tester);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.lightbulb_outline_rounded), findsOneWidget);
  });

  testWidgets('يعرض كارت آخر قراءة لما فيه قراءة', (tester) async {
    when(() => mockGetLastReading.call()).thenAnswer(
      (_) async => Right(
        ReadingSummary(
          id: 'test-1',
          preview: 'نص آخر قراءة',
          capturedAt: DateTime(2024, 1, 1),
          wordCount: 3,
        ),
      ),
    );

    await pumpHomeView(tester);
    await tester.pumpAndSettle();

    expect(find.text('نص آخر قراءة'), findsOneWidget);
  });
}
