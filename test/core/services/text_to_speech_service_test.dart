import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:with_you/core/errors/exceptions.dart';
import 'package:with_you/core/errors/failure_kind.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';

class MockFlutterTts extends Mock implements FlutterTts {}

typedef StartHandler = void Function();
typedef CompletionHandler = void Function();
typedef ErrorHandler = void Function(String message);
typedef ProgressHandler =
    void Function(String text, int start, int end, String word);
void main() {
  late MockFlutterTts mockTts;

  StartHandler? startHandler;
  CompletionHandler? cancelHandler;
  ErrorHandler? errorHandler;
  ProgressHandler? progressHandler;

  setUpAll(() {
    registerFallbackValue(() {});
    registerFallbackValue((String _) {});
    registerFallbackValue((String _, int a, int b, String c) {});
  });

  setUp(() {
    mockTts = MockFlutterTts();

    when(() => mockTts.setLanguage(any())).thenAnswer((_) async => 1);
    when(() => mockTts.setSpeechRate(any())).thenAnswer((_) async => 1);
    when(() => mockTts.setPitch(any())).thenAnswer((_) async => 1);
    when(() => mockTts.setVolume(any())).thenAnswer((_) async => 1);
    when(() => mockTts.awaitSpeakCompletion(any())).thenAnswer((_) async => 1);
    when(() => mockTts.stop()).thenAnswer((_) async => 1);
    when(() => mockTts.speak(any())).thenAnswer((_) async => 1);
    when(
      () => mockTts.isLanguageAvailable(any()),
    ).thenAnswer((_) async => true);

    when(() => mockTts.setStartHandler(any())).thenAnswer((invocation) {
      startHandler = invocation.positionalArguments[0] as StartHandler;
    });
    when(() => mockTts.setCancelHandler(any())).thenAnswer((invocation) {
      cancelHandler = invocation.positionalArguments[0] as CompletionHandler;
    });
    when(() => mockTts.setErrorHandler(any())).thenAnswer((invocation) {
      errorHandler = invocation.positionalArguments[0] as ErrorHandler;
    });
    when(() => mockTts.setProgressHandler(any())).thenAnswer((invocation) {
      progressHandler = invocation.positionalArguments[0] as ProgressHandler;
    });
  });

  TextToSpeechServiceImpl buildService({
    double initialRate = 1.0,
    double initialPitch = 1.0,
  }) {
    return TextToSpeechServiceImpl(
      flutterTts: mockTts,
      initialRate: initialRate,
      initialPitch: initialPitch,
    );
  }

  group('TextToSpeechServiceImpl — الإعدادات الأولية', () {
    test('applies the saved rate and pitch at construction (not just on '
        'slider moves)', () async {
      buildService(initialRate: 1.2, initialPitch: 0.8);

      await Future<void>.delayed(Duration.zero);

      verify(() => mockTts.setSpeechRate(1.2)).called(1);
      verify(() => mockTts.setPitch(0.8)).called(1);
    });

    test(
      'maps the semantic rate for iOS (iOS caps at 1.0, normal = 0.5)',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

        try {
          buildService();
          await Future<void>.delayed(Duration.zero);

          verify(() => mockTts.setSpeechRate(0.5)).called(1);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );

    test('awaits speak completion (onboarding isSpeaking fix)', () async {
      buildService();
      await Future<void>.delayed(Duration.zero);

      verify(() => mockTts.awaitSpeakCompletion(true)).called(1);
    });
  });

  group('TextToSpeechServiceImpl — speak', () {
    test('detects Arabic text and sets the language before speaking', () async {
      final service = buildService();

      await service.speak('أهلاً بالعالم');
      await Future<void>.delayed(Duration.zero);

      verify(() => mockTts.isLanguageAvailable('ar')).called(1);
      verify(() => mockTts.setLanguage('ar')).called(greaterThanOrEqualTo(1));
      verify(() => mockTts.speak('أهلاً بالعالم')).called(1);
    });

    test(
      'throws a clear Arabic error when the Arabic voice is missing',
      () async {
        when(
          () => mockTts.isLanguageAvailable('ar'),
        ).thenAnswer((_) async => false);

        final service = buildService();

        await expectLater(
          service.speak('نص عربي'),
          throwsA(
            isA<VoiceUnavailableException>().having(
              (error) => error.kind,
              'kind',
              FailureKind.arabicVoiceUnavailable,
            ),
          ),
        );

        verifyNever(() => mockTts.speak(any()));
      },
    );

    test("chunks long text under Android's ~4000 char engine limit", () async {
      final service = buildService();

      final longText = List.filled(1500, 'كلمة').join(' ');
      expect(longText.length, greaterThan(7000));

      await service.speak(longText);

      final spoken =
          verify(() => mockTts.speak(captureAny())).captured.cast<String>();

      expect(spoken.length, greaterThan(1));
      for (final chunk in spoken) {
        expect(chunk.length, lessThanOrEqualTo(3500));
      }

      expect(spoken.join(' '), longText);
    });

    test('emits speaking through the state stream', () async {
      final service = buildService();

      final states = <TtsState>[];
      final subscription = service.stateStream.listen(states.add);

      when(() => mockTts.speak(any())).thenAnswer((_) async {
        startHandler?.call();
        return 1;
      });

      await service.speak('نص');
      await Future<void>.delayed(Duration.zero);

      await subscription.cancel();

      expect(states, contains(TtsState.speaking));
    });
  });

  group('TextToSpeechServiceImpl — سباق الحالات (race fix)', () {
    test(
      'a stale cancel from our internal stop never turns the state idle',
      () async {
        final service = buildService();

        final states = <TtsState>[];
        final subscription = service.stateStream.listen(states.add);

        when(() => mockTts.speak(any())).thenAnswer((_) async {
          cancelHandler?.call();
          startHandler?.call();
          return 1;
        });

        await service.speak('نص');
        await Future<void>.delayed(Duration.zero);

        await subscription.cancel();

        expect(states, isNot(contains(TtsState.idle)));
        expect(states, contains(TtsState.speaking));
      },
    );
  });

  group('TextToSpeechServiceImpl — pause & resume', () {
    test('pause stops the engine and reports paused', () async {
      final service = buildService();

      final states = <TtsState>[];
      final subscription = service.stateStream.listen(states.add);

      await service.pause();
      await Future<void>.delayed(Duration.zero);

      await subscription.cancel();

      verify(() => mockTts.stop()).called(1);
      expect(states.last, TtsState.paused);
    });

    test(
      'resume speaks the remaining words from the last spoken word',
      () async {
        final service = buildService();

        const text = 'واحد اثنين ثلاثة أربعة خمسة';

        when(() => mockTts.speak(any())).thenAnswer((_) async {
          progressHandler?.call(text, 11, 16, 'ثلاثة');
          return 1;
        });

        await service.speak(text);

        verify(() => mockTts.speak(text)).called(1);

        await service.pause();

        await service.resume();

        verify(() => mockTts.speak('ثلاثة أربعة خمسة')).called(1);
      },
    );

    test(
      'resume with no progress reported starts from the beginning',
      () async {
        final service = buildService();

        const text = 'واحد اثنين ثلاثة';

        await service.speak(text);
        await service.pause();
        await service.resume();

        verify(() => mockTts.speak(text)).called(2);
      },
    );

    test('resume with no progress events resumes from the current chunk '
        '(not the whole text)', () async {
      final service = buildService();

      final words = List.generate(1200, (i) => 'كلمة$i');
      final longText = words.join(' ');

      final calls = <String>[];
      final chunk0Gate = Completer<int>();
      final chunk1Gate = Completer<int>();

      when(() => mockTts.speak(any())).thenAnswer((invocation) {
        calls.add(invocation.positionalArguments[0] as String);
        if (calls.length == 1) return chunk0Gate.future;
        if (calls.length == 2) return chunk1Gate.future;
        return Future.value(1);
      });

      final speaking = service.speak(longText);

      await Future<void>.delayed(Duration.zero);
      expect(calls.length, 1);

      chunk0Gate.complete(1);

      await Future<void>.delayed(Duration.zero);
      expect(calls.length, 2);

      await service.pause();

      await speaking;

      await service.resume();

      expect(calls.length, greaterThanOrEqualTo(3));
      expect(calls[2], calls[1]);
      expect(calls[2], isNot(longText));
    });

    test('stop clears the resume position', () async {
      final service = buildService();

      const text = 'واحد اثنين ثلاثة';

      when(() => mockTts.speak(any())).thenAnswer((_) async {
        progressHandler?.call(text, 0, 4, 'واحد');
        return 1;
      });

      await service.speak(text);
      await service.stop();

      final states = <TtsState>[];
      final subscription = service.stateStream.listen(states.add);

      await service.resume();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states, isNot(contains(TtsState.speaking)));
    });
  });

  group('TextToSpeechServiceImpl — word highlighting across chunks', () {
    test('word indices are global across chunk boundaries', () async {
      final service = buildService();

      final words = List.generate(900, (i) => 'كلمة$i');
      final longText = words.join(' ');

      final indices = <int>[];
      final subscription = service.wordStream.listen(indices.add);

      when(() => mockTts.speak(any())).thenAnswer((invocation) async {
        final chunk = invocation.positionalArguments[0] as String;

        progressHandler?.call(chunk, chunk.length - 4, chunk.length, 'آخر');
        return 1;
      });

      await service.speak(longText);
      await subscription.cancel();

      expect(indices, isNotEmpty);
      for (var i = 1; i < indices.length; i++) {
        expect(indices[i], greaterThan(indices[i - 1]));
      }
    });
  });

  group('TextToSpeechServiceImpl — استئناف بإبراز صحيح (resume fix)', () {
    test(
      'word indices stay global after resume (no jump back to zero)',
      () async {
        final service = buildService();

        const text = 'واحد اثنين ثلاثة أربعة خمسة ستة سبعة';

        final indices = <int>[];
        final subscription = service.wordStream.listen(indices.add);

        when(() => mockTts.speak(any())).thenAnswer((invocation) async {
          final chunk = invocation.positionalArguments[0] as String;

          final words = chunk.split(' ');
          final lastWordStart = chunk.indexOf(words.last);
          progressHandler?.call(chunk, lastWordStart, chunk.length, 'آخر');
          return 1;
        });

        await service.speak(text);

        await service.pause();
        indices.clear();

        await service.resume();
        await Future<void>.delayed(Duration.zero);

        expect(indices, isNotEmpty);
        expect(indices.last, 6);

        await subscription.cancel();
      },
    );

    test('a second pause resumes from the true global position', () async {
      final service = buildService();

      const text = 'واحد اثنين ثلاثة أربعة خمسة ستة سبعة';

      when(() => mockTts.speak(any())).thenAnswer((invocation) async {
        final chunk = invocation.positionalArguments[0] as String;
        final words = chunk.split(' ');
        final lastWordStart = chunk.indexOf(words.last);
        progressHandler?.call(chunk, lastWordStart, chunk.length, 'آخر');
        return 1;
      });

      await service.speak(text);
      await service.pause();

      await service.resume();
      await service.pause();

      await service.resume();

      verify(() => mockTts.speak('سبعة')).called(2);
    });

    test(
      'a fresh speak after a previous text does not inherit the old position',
      () async {
        final service = buildService();

        when(() => mockTts.speak(any())).thenAnswer((_) async {
          progressHandler?.call('واحد اثنين ثلاثة', 11, 16, 'ثلاثة');
          return 1;
        });

        await service.speak('واحد اثنين ثلاثة');
        await service.stop();

        when(() => mockTts.speak(any())).thenAnswer((_) async => 1);

        await service.speak('أ ب ج د');
        await service.pause();
        await service.resume();

        verify(() => mockTts.speak('أ ب ج د')).called(2);
      },
    );
  });

  group('TextToSpeechServiceImpl — error handling', () {
    test('a native speech error surfaces as SpeechException', () async {
      when(() => mockTts.speak(any())).thenThrow(Exception('boom'));

      final service = buildService();

      await expectLater(service.speak('نص'), throwsA(isA<SpeechException>()));
    });

    test('a native error event resets the state to idle', () async {
      final service = buildService();

      final states = <TtsState>[];
      final subscription = service.stateStream.listen(states.add);

      errorHandler?.call('engine died');

      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states.last, TtsState.idle);
    });
  });

  test('a progress event past the end of the text does not throw', () async {
    final service = buildService();

    final indices = <int>[];
    final subscription = service.wordStream.listen(indices.add);

    when(() => mockTts.speak(any())).thenAnswer((_) async {
      progressHandler?.call('نص قصير', 999, 1005, '');
      return 1;
    });

    await service.speak('نص قصير');
    await subscription.cancel();

    expect(indices, isNotEmpty);
  });

  test('a failure that arrives after speak starts still surfaces', () async {
    when(
      () => mockTts.speak(any()),
    ).thenAnswer((_) => Future<int>.error(Exception('engine died late')));

    final service = buildService();

    await expectLater(service.speak('نص'), throwsA(isA<SpeechException>()));
  });
}
