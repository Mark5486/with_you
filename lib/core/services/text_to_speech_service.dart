import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../constants/app_strings.dart';
import '../errors/error_handlers.dart';
import '../errors/exceptions.dart';

enum TtsState { idle, speaking, paused, completed }

abstract interface class TextToSpeechService {
  Future<void> speak(String text);


  Future<void> pause();


  Future<void> resume();


  Future<void> stop();

  Future<void> setSpeechRate(double rate);

  Future<void> setPitch(double pitch);

  Future<bool> isLanguageAvailable(String language);

  Stream<TtsState> get stateStream;

  Stream<int> get wordStream;
}




















class TextToSpeechServiceImpl
    with SpeechErrorHandler
    implements TextToSpeechService {
  TextToSpeechServiceImpl({
    FlutterTts? flutterTts,
    double initialRate = 1.0,
    double initialPitch = 1.0,
  }) : _flutterTts = flutterTts ?? FlutterTts() {




    unawaited(_flutterTts.setLanguage('ar'));
    unawaited(_flutterTts.setSpeechRate(_toPlatformRate(initialRate)));
    unawaited(_flutterTts.setPitch(initialPitch));
    unawaited(_flutterTts.setVolume(1.0));



    unawaited(
      _flutterTts.awaitSpeakCompletion(true).catchError((Object _) {}),
    );

    _flutterTts.setStartHandler(() {
      _speakQueued = false;
      _emit(TtsState.speaking);
    });

    _flutterTts.setCompletionHandler(() {
      if (_stopRequested || _speakQueued) return;


      if (_currentChunkIndex < _chunks.length - 1) return;
      _emit(TtsState.completed);
    });

    _flutterTts.setPauseHandler(() {
      _emit(TtsState.paused);
    });

    _flutterTts.setContinueHandler(() {
      _emit(TtsState.speaking);
    });

    _flutterTts.setCancelHandler(() {



      if (_stopRequested || _speakQueued) return;
      _emit(TtsState.idle);
    });

    _flutterTts.setErrorHandler((message) {
      _speakQueued = false;
      _stopRequested = false;
      _emit(TtsState.idle);
    });

    _flutterTts.setProgressHandler((text, start, end, word) {


      final chunkWordIndex = text
          .substring(0, start)
          .trim()
          .split(RegExp(r'\s+'))
          .where((chunk) => chunk.isNotEmpty)
          .length;

      final globalIndex = _currentChunkWordOffset + chunkWordIndex;
      _lastWordIndex = globalIndex;
      _wordController.add(globalIndex);
    });
  }


  static const int _maxChunkChars = 3500;

  final FlutterTts _flutterTts;

  final StreamController<TtsState> _stateController =
      StreamController<TtsState>.broadcast();

  final StreamController<int> _wordController =
      StreamController<int>.broadcast();


  int _generation = 0;
  final List<void Function()> _awaiters = [];


  bool _speakQueued = false;
  bool _stopRequested = false;
  List<String> _chunks = const [];
  int _currentChunkIndex = 0;
  int _currentChunkWordOffset = 0;


  List<String> _words = const [];
  int _lastWordIndex = -1;
  int _resumeWordIndex = -1;

  /// إيقاف أصلي من المحرك على الويب (speechSynthesis.pause) — لما
  /// ينجح، الاستئناف بيرجع للمحرك نفسه مش لفهرسنا.
  bool _nativePaused = false;

  @override
  Stream<TtsState> get stateStream => _stateController.stream;

  @override
  Stream<int> get wordStream => _wordController.stream;

  @override
  Future<void> speak(String text) async {
    _words = _splitWords(text);
    _resumeWordIndex = -1;


    _lastWordIndex = -1;
    await _startUtterance(text);
  }

  @override
  Future<void> pause() async {
    // الويب: إيقاف حقيقي من المحرك — بيفحظ الموضع بالحرف حتى مع
    // أصوات جوجل الشبكية اللي كروم ما بيبعتلهاش onboundary، وده
    // كان بيخلي الاستئناف يرجع من أول النص (البلاغ الأصلي).
    if (kIsWeb) {
      try {
        await _flutterTts.pause();
        _nativePaused = true;
        _emit(TtsState.paused);
        return;
      } catch (_) {
        // بلاجن قديم من غير pause على الويب → الطريق اليدوي تحت.
      }
    }

    _stopRequested = true;

    // من غير إشارات تقدم (أندرويد < API 26 / صوت ما بيبعتش حدود):
    // بنرجع لبداية الـ chunk الحالي بدل بداية النص كله.
    _resumeWordIndex = _lastWordIndex >= 0
        ? _lastWordIndex
        : (_currentChunkWordOffset > 0 ? _currentChunkWordOffset : 0);
    _bumpGeneration();
    await _flutterTts.stop();
    _emit(TtsState.paused);
  }

  @override
  Future<void> resume() async {
    // استئناف الويب الأصلي: نداء speak وهو الحالة paused بيتحول
    // جوه البلاجن إلى speechSynthesis.resume() — بيكمل من نفس
    // الحرف اللي وقف عنده، من غير أي حساب عندنا.
    if (kIsWeb && _nativePaused) {
      _nativePaused = false;

      if (_chunks.isNotEmpty) {
        await _flutterTts.speak(_chunks[_currentChunkIndex]);
      }

      _emit(TtsState.speaking);
      return;
    }

    final index = _resumeWordIndex;

    if (index < 0 || index >= _words.length) {

      if (_words.isNotEmpty) {
        await _startUtterance(_words.join(' '));
      }
      return;
    }



    await _startUtterance(_words.sublist(index).join(' '), wordOffset: index);
  }

  @override
  Future<void> stop() async {
    _stopRequested = true;
    _nativePaused = false;
    _resumeWordIndex = -1;
    _lastWordIndex = -1;
    _bumpGeneration();
    await _flutterTts.stop();
    _emit(TtsState.idle);
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    await _flutterTts.setSpeechRate(_toPlatformRate(rate));
  }

  @override
  Future<void> setPitch(double pitch) async {
    await _flutterTts.setPitch(pitch);
  }

  @override
  Future<bool> isLanguageAvailable(String language) async {
    final available = await _flutterTts.isLanguageAvailable(language);
    return available ?? false;
  }




  int _bumpGeneration() {
    _generation++;
    final awaiters = List<void Function()>.of(_awaiters);
    _awaiters.clear();
    for (final release in awaiters) {
      release();
    }
    return _generation;
  }



  Future<void> _raceUtterance(Future<dynamic> utterance) {
    final completer = Completer<void>();

    void release() {
      if (!completer.isCompleted) completer.complete();
    }

    _awaiters.add(release);

    utterance.whenComplete(() {
      _awaiters.remove(release);
      release();
    });

    return completer.future;
  }

  Future<void> _startUtterance(String text, {int wordOffset = 0}) async {
    final trimmed = text.trim();

    if (trimmed.isEmpty) {
      _emit(TtsState.idle);
      return;
    }



    final generation = _bumpGeneration();
    _stopRequested = false;
    _nativePaused = false;
    _speakQueued = true;

    try {
      final language = _detectLanguage(trimmed);



      if (!await _isLanguageAvailableSafe(language)) {
        throw SpeechException(
          language == 'ar'
              ? AppStrings.arabicVoiceUnavailable
              : AppStrings.englishVoiceUnavailable,
        );
      }

      await _flutterTts.stop();
      await _flutterTts.setLanguage(language);

      _chunks = _chunkText(trimmed);

      _currentChunkWordOffset = wordOffset;

      for (var i = 0; i < _chunks.length; i++) {
        if (generation != _generation || _stopRequested) break;

        _currentChunkIndex = i;
        await _raceUtterance(_flutterTts.speak(_chunks[i]));



        if (generation != _generation || _stopRequested) break;


        _currentChunkWordOffset += _splitWords(_chunks[i]).length;
      }
    } catch (error) {
      if (error is SpeechException) rethrow;
      throw handleSpeechException(error);
    } finally {


      if (generation == _generation) {
        _speakQueued = false;
      }
    }
  }

  Future<bool> _isLanguageAvailableSafe(String language) async {
    try {
      return await _flutterTts.isLanguageAvailable(language) ?? true;
    } catch (_) {

      return true;
    }
  }

  List<String> _chunkText(String text) {
    if (kIsWeb || text.length <= _maxChunkChars) return [text];

    final words = text.split(' ');
    final chunks = <String>[];
    final current = StringBuffer();

    for (final word in words) {
      if (current.isNotEmpty &&
          current.length + 1 + word.length > _maxChunkChars) {
        chunks.add(current.toString());
        current.clear();
      }
      if (current.isNotEmpty) current.write(' ');
      current.write(word);
    }
    if (current.isNotEmpty) chunks.add(current.toString());

    return chunks;
  }

  List<String> _splitWords(String text) {
    return text
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
  }

  String _detectLanguage(String text) {
    final arabicCount = RegExp(r'[\u0600-\u06FF]').allMatches(text).length;
    final latinCount = RegExp(r'[a-zA-Z]').allMatches(text).length;

    return arabicCount >= latinCount ? 'ar' : 'en';
  }




  double _toPlatformRate(double rate) {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return (rate * 0.5).clamp(0.0, 1.0);
    }
    return rate;
  }

  void _emit(TtsState state) {
    if (!_stateController.isClosed) {
      _stateController.add(state);
    }
  }
}
