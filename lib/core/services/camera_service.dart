import 'package:camera/camera.dart' as camera;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:with_you/core/errors/error_handlers.dart';

import '../errors/exceptions.dart';

abstract interface class CameraService {
  Future<void> initialize();

  Future<camera.XFile> capture();

  Future<void> toggleTorch();

  Future<void> dispose();

  bool get isInitialized;

  bool get isTorchOn;

  bool get isTorchAvailable;

  Widget buildPreview();
}

class CameraServiceImpl with CameraErrorHandler implements CameraService {
  camera.CameraController? _controller;

  /// تهيئة واحدة مشتركة: كل منادي بيلحق بنفس الـ Future بدل ما يفتح
  /// تهيئة موازية — سيناريو نافذة الإذن أول تشغيل (inactive → resumed
  /// والتهيئة الأولى لسه شغالة) كان بيصنع كونترولرين وواحد يتسرّب
  /// ويحبس الكاميرا ("Camera in use").
  Future<void>? _initializeFuture;

  /// جيل التهيئة: بيزيد مع كل dispose. أي تهيئة قديمة لقيت الجيل
  /// اتغيّر بتقفل الكونترولر اللي طلعت بيه بنفسها بدل ما تعيش
  /// بعيد عن عين الـ UI.
  int _generation = 0;

  bool _isTorchOn = false;

  @override
  bool get isInitialized => _controller?.value.isInitialized ?? false;

  @override
  bool get isTorchOn => _isTorchOn;

  @override
  bool get isTorchAvailable => !kIsWeb;

  @override
  Future<void> initialize() {
    if (isInitialized) return Future<void>.value();

    // المنادي التاني بيلحق بنفس التهيئة الجارية — مش "تم" مزيفة
    // قبل ما الكاميرا تفتح فعلاً (كان بيسبب شاشة سودا عالقة).
    return _initializeFuture ??= _doInitialize(_generation);
  }

  Future<void> _doInitialize(int generation) async {
    try {
      final cameras = await camera.availableCameras();

      if (cameras.isEmpty) {
        throw const CameraException();
      }

      final preferredCamera = cameras.firstWhere(
        (device) => device.lensDirection == camera.CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = camera.CameraController(
        preferredCamera,
        camera.ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();

      // الـ dispose اتنادي وهو بيهيّئ (التطبيق راح الخلفية في نص
      // التهيئة): بنقفل اللي اتصنع بدل ما نسيبه يعيش من غير UI.
      if (generation != _generation) {
        await controller.dispose();
        return;
      }

      _controller = controller;
    } catch (error) {
      throw handleCameraException(error);
    } finally {
      _initializeFuture = null;
    }
  }

  @override
  Future<camera.XFile> capture() async {
    final controller = _controller;

    if (controller == null || !isInitialized) {
      throw const CameraException();
    }

    try {
      return await controller.takePicture();
    } catch (error) {
      throw handleCameraException(error);
    }
  }

  @override
  Future<void> toggleTorch() async {
    final controller = _controller;

    if (controller == null || !isInitialized || !isTorchAvailable) return;

    try {
      await controller.setFlashMode(
        _isTorchOn ? camera.FlashMode.off : camera.FlashMode.torch,
      );

      _isTorchOn = !_isTorchOn;
    } catch (error) {
      throw handleCameraException(error);
    }
  }

  @override
  Widget buildPreview() {
    final controller = _controller;

    if (controller == null || !isInitialized) {
      throw const CameraException();
    }

    return camera.CameraPreview(controller);
  }

  @override
  Future<void> dispose() async {
    // أي تهيئة جارية من اللحظة دي وطالع بتّه أجوبة — لو خلصت
    // بعد كده هتلاقي الجيل اتغيّر وتقفل نفسها.
    _generation++;

    final inFlight = _initializeFuture;
    _initializeFuture = null;

    // نمسك المرجع محليًا ونعمّل الحقول الأول: أي سؤال عن الحالة
    // في نص المسح (rebuild مثلًا) يشوف "مش مهيّأة" بدل كونترولر ميت.
    final controller = _controller;

    _controller = null;
    _isTorchOn = false;

    await controller?.dispose();

    // التهيئة اللي كانت شغالة وقت الـ dispose: بنستنى تخلص عشان
    // مفيش dispose متأخر يحصل بعد ما الـ service يبقى مستخدم تاني.
    if (inFlight != null) {
      try {
        await inFlight;
      } catch (_) {
        // فشل تهيئة قديمة — مش شغلانة الـ dispose الحالية.
      }
    }
  }
}
