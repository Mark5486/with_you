import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

Map<String, Object?> readArb(String name) {
  final decoded = jsonDecode(File('lib/l10n/$name').readAsStringSync());

  return Map<String, Object?>.from(decoded as Map<String, Object?>);
}

Set<String> messageKeys(Map<String, Object?> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

void main() {
  group('ARB files', () {
    test('Arabic and English define exactly the same keys', () {
      final ar = messageKeys(readArb('app_ar.arb'));
      final en = messageKeys(readArb('app_en.arb'));

      expect(ar.difference(en), isEmpty);
      expect(en.difference(ar), isEmpty);
    });

    test('no message is empty', () {
      for (final name in ['app_ar.arb', 'app_en.arb']) {
        final arb = readArb(name);
        for (final key in messageKeys(arb)) {
          if (key == '@@locale') continue;
          expect((arb[key] ?? '').toString().trim(), isNotEmpty, reason: key);
        }
      }
    });
  });

  group('locale resolution', () {
    test('supports Arabic and English only', () {
      expect(
        AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
        {'ar', 'en'},
      );
    });

    test('device locale maps to a supported locale', () {
      expect(resolveAppLocale(const Locale('en', 'US')), const Locale('en'));
      expect(resolveAppLocale(const Locale('ar', 'EG')), const Locale('ar'));
    });

    test('unsupported or missing device locale falls back to Arabic', () {
      expect(resolveAppLocale(const Locale('fr')), const Locale('ar'));
      expect(resolveAppLocale(null), const Locale('ar'));
    });

    test('language code lookup', () {
      expect(localizationsForCode('en').appName, 'With You');
      expect(localizationsForCode('ar').appName, 'ويز يو');
      expect(localizationsForCode(null).appName, 'ويز يو');
      expect(localizationsForCode('xx').appName, 'ويز يو');
    });
  });

  group('parameterised messages', () {
    final ar = localizationsForCode('ar');
    final en = localizationsForCode('en');

    test('word count plurals in Arabic', () {
      expect(ar.wordCountLabel(1), 'كلمة واحدة');
      expect(ar.wordCountLabel(2), 'كلمتين');
      expect(ar.wordCountLabel(3), '3 كلمات');
      expect(ar.wordCountLabel(10), '10 كلمات');
      expect(ar.wordCountLabel(11), '11 كلمة');
      expect(ar.wordCountLabel(120), '120 كلمة');
    });

    test('word count plurals in English', () {
      expect(en.wordCountLabel(1), '1 word');
      expect(en.wordCountLabel(5), '5 words');
    });

    test('reading meta combines language label and word count', () {
      expect(en.readingMeta('English', 3), 'English • 3 words');
      expect(ar.readingMeta('عربي', 2), 'عربي • كلمتين');
    });

    test('step and semantic labels interpolate values', () {
      expect(en.onboardingStepLabel(2, 3), 'Step 2 of 3');
      expect(ar.onboardingStepLabel(2, 3), 'صفحة 2 من 3');
      expect(en.speechRateSemanticLabel('1.0'), contains('1.0'));
      expect(ar.speechPitchSemanticLabel('0.5'), contains('0.5'));
    });

    test('apostrophes survive in English messages', () {
      expect(en.onboardingStart, "Let's start");
    });
  });

  testWidgets('delegate resolves the locale given to the app', (tester) async {
    late AppLocalizations seen;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) {
            seen = AppLocalizations.of(context);

            return const SizedBox();
          },
        ),
      ),
    );

    expect(seen.localeName, 'en');
  });
}
