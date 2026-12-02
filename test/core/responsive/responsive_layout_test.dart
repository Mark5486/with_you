import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/core/widgets/error_state_view.dart';
import 'package:with_you/features/history/presentation/screen/widgets/history_empty_state.dart';
import 'package:with_you/features/home/presentation/widgets/read_button.dart';
import 'package:with_you/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:with_you/features/onboarding/presentation/widgets/onboarding_step_view.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

void main() {
  const phonePortrait = Size(390, 844);
  const phoneLandscape = Size(844, 390);
  const tabletPortrait = Size(820, 1180);

  Widget wrap(Widget child, {double textScale = 1.0}) {
    return MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('ar'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: child),
      ),
    );
  }

  Future<void> pumpAt(
    WidgetTester tester,
    Widget child, {
    required Size size,
    double textScale = 1.0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrap(child, textScale: textScale));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  }

  const longMessage =
      'حدث خطأ غير متوقع أثناء قراءة النص من الصورة، حاول مرة تانية بعد ما تظبط الإضاءة والمسافة بين الموبايل والورقة';

  group('responsive layouts', () {
    for (final size in [phonePortrait, phoneLandscape, tabletPortrait]) {
      testWidgets('ErrorStateView fits ${size.width}x${size.height}', (
        tester,
      ) async {
        await pumpAt(
          tester,
          ErrorStateView(message: longMessage, onRetry: () {}),
          size: size,
        );

        expect(find.byType(ErrorStateView), findsOneWidget);
      });

      testWidgets('OnboardingStepView fits ${size.width}x${size.height}', (
        tester,
      ) async {
        await pumpAt(
          tester,
          const OnboardingStepView(step: OnboardingStep.welcome),
          size: size,
        );

        expect(find.byType(OnboardingStepView), findsOneWidget);
      });

      testWidgets('HistoryEmptyState fits ${size.width}x${size.height}', (
        tester,
      ) async {
        await pumpAt(tester, const HistoryEmptyState(), size: size);

        expect(find.byType(HistoryEmptyState), findsOneWidget);
      });

      testWidgets('ReadButton fits ${size.width}x${size.height}', (
        tester,
      ) async {
        await pumpAt(tester, const ReadButton(), size: size);

        expect(find.byType(ReadButton), findsOneWidget);
      });
    }

    testWidgets('ErrorStateView fits with the large font setting on', (
      tester,
    ) async {
      await pumpAt(
        tester,
        ErrorStateView(message: longMessage, onRetry: () {}),
        size: phonePortrait,
        textScale: 1.3,
      );

      expect(find.byType(ErrorStateView), findsOneWidget);
    });

    testWidgets('OnboardingStepView fits with the large font setting on', (
      tester,
    ) async {
      await pumpAt(
        tester,
        const OnboardingStepView(step: OnboardingStep.cameraPermission),
        size: phonePortrait,
        textScale: 1.3,
      );

      expect(find.byType(OnboardingStepView), findsOneWidget);
    });
  });
}
