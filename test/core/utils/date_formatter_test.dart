import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/core/utils/date_formatter.dart';

void main() {
  group('AppDateFormatter.isSameDay', () {
    test('is true for the same calendar day at different times', () {
      expect(
        AppDateFormatter.isSameDay(
          DateTime(2026, 3, 5, 1),
          DateTime(2026, 3, 5, 23, 59),
        ),
        true,
      );
    });

    test('is false across midnight and across years', () {
      expect(
        AppDateFormatter.isSameDay(
          DateTime(2026, 3, 5, 23, 59),
          DateTime(2026, 3, 6),
        ),
        false,
      );

      expect(
        AppDateFormatter.isSameDay(DateTime(2025, 3, 5), DateTime(2026, 3, 5)),
        false,
      );
    });
  });

  test('isoDate pads months and days', () {
    expect(AppDateFormatter.isoDate(DateTime(2026, 3, 5)), '2026-03-05');
  });

  testWidgets('shortDate follows the app locale', (tester) async {
    final formatted = <String, String>{};

    Future<void> pumpWithLocale(Locale locale) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) {
              formatted[locale.languageCode] = AppDateFormatter.shortDate(
                context,
                DateTime(2026, 3, 5),
              );

              return const SizedBox.shrink();
            },
          ),
        ),
      );
    }

    await pumpWithLocale(const Locale('en'));
    await pumpWithLocale(const Locale('ar'));

    expect(
      formatted['en'],
      isNot(AppDateFormatter.isoDate(DateTime(2026, 3, 5))),
    );
    expect(formatted['ar'], isNot(equals(formatted['en'])));
  });

  testWidgets('shortDate falls back to ISO without localizations', (
    tester,
  ) async {
    late String formatted;

    await tester.pumpWidget(
      Builder(
        builder: (context) {
          formatted = AppDateFormatter.shortDate(context, DateTime(2026, 3, 5));

          return const SizedBox.shrink();
        },
      ),
    );

    expect(formatted, '2026-03-05');
  });
}
