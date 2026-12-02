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

  Widget? buildPreview();
}

class CameraServiceImpl with CameraErrorHandler implements CameraService {
  camera.CameraController? _controller;

  Future<void>? _initializeFuture;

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
  Widget? buildPreview() {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) return null;

    return camera.CameraPreview(controller);
  }

  @override
  Future<void> dispose() async {
    _generation++;

    final inFlight = _initializeFuture;
    _initializeFuture = null;

    final controller = _controller;

    _controller = null;
    _isTorchOn = false;

    await controller?.dispose();

    if (inFlight != null) {
      try {
        await inFlight;
      } catch (_) {}
    }
  }
}
