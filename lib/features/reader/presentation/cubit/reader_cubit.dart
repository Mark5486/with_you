import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:with_you/core/errors/exceptions.dart';
import 'package:with_you/core/errors/failures.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';
import 'package:with_you/features/reader/domain/usecases/capture_and_recognize_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/start_camera_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/stop_camera_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/toggle_torch_usecase.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_state.dart';

class ReaderCubit extends Cubit<ReaderState> {
  ReaderCubit(
    this._startCameraUseCase,
    this._stopCameraUseCase,
    this._toggleTorchUseCase,
    this._captureAndRecognizeUseCase,
    this._getReadingUseCase,
    this._saveReadingUseCase, {
    required this.readingId,
    required TextToSpeechService ttsService,
  }) : _ttsService = ttsService,
       super(ReaderInitial()) {
    _listenToTts();

    if (readingId.isEmpty) {

      startCamera();
    } else {
      loadReading(readingId);
    }
  }

  final StartCameraUseCase _startCameraUseCase;
  final StopCameraUseCase _stopCameraUseCase;
  final ToggleTorchUseCase _toggleTorchUseCase;
  final CaptureAndRecognizeUseCase _captureAndRecognizeUseCase;
  final GetReadingUseCase _getReadingUseCase;
  final SaveReadingUseCase _saveReadingUseCase;

  final String readingId;

  final TextToSpeechService _ttsService;

  StreamSubscription? _ttsStateSubscription;
  StreamSubscription? _ttsWordSubscription;

  bool _isCapturing = false;



  Future<void> startCamera() async {
    emit(const ReaderCamera());

    final result = await _startCameraUseCase();

    if (isClosed) return;

    result.fold(
      (failure) => emit(
        ReaderError(
          failure.message,

          isPermissionDenied: failure is PermissionFailure,
        ),
      ),
      (torchAvailable) => emit(
        ReaderCamera(isInitializing: false, isTorchAvailable: torchAvailable),
      ),
    );
  }

  Future<void> toggleTorch() async {
    final currentState = state;

    if (currentState is! ReaderCamera || currentState.isInitializing) return;

    final result = await _toggleTorchUseCase();

    if (isClosed) return;



    final latest = state;

    if (latest is! ReaderCamera || latest.isInitializing) return;

    result.fold(
      (failure) => emit(ReaderError(failure.message)),
      (torchOn) => emit(latest.copyWith(isTorchOn: torchOn)),
    );
  }



  Future<void> handleAppBackground() async {
    if (state is! ReaderCamera) return;

    // الترتيب مش رفاهية: نبعت حالة "بيهيّئ" الأول عشان المعاينة تتنشل
    // من الشجرة، وبعدين نمسح الكونترولر — لو عملنا العكس هيبقى إحنا
    // بنمسح كونترولر وCameraPreview لسه ماسكه = كراش أندرويد.
    emit(const ReaderCamera());

    // فشل القفل مش مشكلة تستاهل شاشة خطأ — بنسكتش بس.
    await _stopCameraUseCase();
  }

  Future<void> handleAppResume() async {
    final currentState = state;

    if (currentState is ReaderCamera && currentState.isInitializing) {
      await startCamera();
    }
  }



  Future<void> captureReading() async {
    if (_isCapturing) return;

    _isCapturing = true;
    emit(ReaderLoading());

    try {
      final result = await _captureAndRecognizeUseCase();

      if (isClosed) return;



      await result.fold(
        (failure) async {
          emit(ReaderError(failure.message));
        },
        (reading) async {


          await _stopCameraUseCase();

          if (isClosed) return;

          emit(ReaderSuccess(reading: reading));


          unawaited(speak());
        },
      );
    } finally {
      _isCapturing = false;
    }
  }

  Future<void> loadReading(String id) async {
    emit(ReaderLoading());

    final result = await _getReadingUseCase(readingId: id);

    if (isClosed) return;

    result.fold((failure) => emit(ReaderError(failure.message)), (reading) {
      emit(ReaderSuccess(reading: reading));
      speak();
    });
  }


  Future<void> startNewReading() async {
    if (state is! ReaderSuccess) return;

    await _ttsService.stop();

    if (isClosed) return;

    await startCamera();
  }



  Future<void> speak() async {
    final currentState = state;

    if (currentState is! ReaderSuccess) return;

    await _speakSafely(currentState);
  }

  Future<void> pauseSpeaking() async {
    await _ttsService.pause();
  }

  Future<void> resumeSpeaking() async {
    await _ttsService.resume();
  }

  Future<void> stopSpeaking() async {
    await _ttsService.stop();
  }

  Future<void> togglePlayPause() async {
    final currentState = state;

    if (currentState is! ReaderSuccess) return;

    switch (currentState.ttsState) {
      case TtsPlaybackState.speaking:
        await pauseSpeaking();
      case TtsPlaybackState.paused:

        await resumeSpeaking();
      case TtsPlaybackState.idle:
      case TtsPlaybackState.completed:
        await speak();
    }
  }

  Future<void> _speakSafely(ReaderSuccess currentState) async {


    if (currentState.speakError != null) {
      emit(currentState.copyWith(clearSpeakError: true));
    }

    try {
      await _ttsService.speak(currentState.reading.text);
    } on AppException catch (error) {

      if (isClosed || state is! ReaderSuccess) return;

      emit((state as ReaderSuccess).copyWith(speakError: error.message));
    } catch (_) {

    }
  }

  Future<void> saveToHistory() async {
    final currentState = state;

    if (currentState is! ReaderSuccess || currentState.isSaving) return;

    emit(currentState.copyWith(isSaving: true, clearSaveError: true));

    final result = await _saveReadingUseCase(reading: currentState.reading);

    if (isClosed || state is! ReaderSuccess) return;

    final latestState = state as ReaderSuccess;

    result.fold(
      (failure) => emit(
        latestState.copyWith(isSaving: false, saveError: failure.message),
      ),
      (savedReading) =>
          emit(latestState.copyWith(isSaving: false, reading: savedReading)),
    );
  }

  void _listenToTts() {
    _ttsStateSubscription = _ttsService.stateStream.listen(
      _onTtsState,
      onError: (_) {},
    );

    _ttsWordSubscription = _ttsService.wordStream.listen((wordIndex) {
      if (isClosed) return;

      final currentState = state;

      if (currentState is! ReaderSuccess) return;

      emit(currentState.copyWith(highlightedWordIndex: wordIndex));
    }, onError: (_) {});
  }

  void _onTtsState(TtsState ttsState) {
    if (isClosed) return;

    final currentState = state;

    if (currentState is! ReaderSuccess) return;

    TtsPlaybackState playbackState;

    switch (ttsState) {
      case TtsState.speaking:
        playbackState = TtsPlaybackState.speaking;
      case TtsState.paused:
        playbackState = TtsPlaybackState.paused;
      case TtsState.completed:
        playbackState = TtsPlaybackState.completed;
      case TtsState.idle:
        playbackState = TtsPlaybackState.idle;
    }

    emit(currentState.copyWith(ttsState: playbackState));
  }

  Future<void> retry() async {
    if (readingId.isEmpty) {
      await startCamera();
    } else {
      await loadReading(readingId);
    }
  }

  @override
  Future<void> close() async {
    await _ttsStateSubscription?.cancel();
    await _ttsWordSubscription?.cancel();
    await _ttsService.stop();


    await _stopCameraUseCase();

    return super.close();
  }
}
