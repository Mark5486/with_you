import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/constants/app_strings.dart';
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/core/services/camera_service.dart';
import 'package:with_you/core/widgets/error_state_view.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_cubit.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_state.dart';
import 'package:with_you/features/reader/presentation/widgets/reading_text_card.dart';
import 'package:with_you/features/reader/presentation/widgets/speech_controls_bar.dart';

class ReaderView extends StatefulWidget {
  const ReaderView({super.key});

  @override
  State<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (!mounted) return;

    switch (lifecycleState) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        context.read<ReaderCubit>().handleAppBackground();
      case AppLifecycleState.resumed:
        context.read<ReaderCubit>().handleAppResume();
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReaderCubit, ReaderState>(
      listenWhen: _shouldShowError,
      listener: _showError,
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: const SafeArea(child: _ReaderBody()),
      ),
    );
  }

  bool _shouldShowError(ReaderState previous, ReaderState current) {
    if (current is ReaderError) return true;

    if (current is! ReaderSuccess) return false;

    final previousSuccess = previous is ReaderSuccess ? previous : null;

    final saveErrorChanged =
        current.saveError != null &&
        current.saveError != previousSuccess?.saveError;

    final speakErrorChanged =
        current.speakError != null &&
        current.speakError != previousSuccess?.speakError;

    return saveErrorChanged || speakErrorChanged;
  }

  void _showError(BuildContext context, ReaderState state) {
    String? message;

    if (state is ReaderError) {
      message = state.message;
    } else if (state is ReaderSuccess) {
      message = state.saveError ?? state.speakError;
    }

    if (message == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text(AppStrings.reader),
      actions: const [_NewReadingButton(), _SaveReadingButton()],
    );
  }
}

class _ReaderBody extends StatelessWidget {
  const _ReaderBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderCubit, ReaderState>(
      builder: (context, state) {
        if (state is ReaderCamera) {
          return CameraPreviewArea(state: state);
        }

        if (state is ReaderLoading || state is ReaderInitial) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: AppSizes.paddingMedium),
                Text(AppStrings.recognizing),
              ],
            ),
          );
        }

        if (state is ReaderError) {
          if (state.isPermissionDenied) {
            return PermissionDeniedView(
              onRetry: () => context.read<ReaderCubit>().retry(),
            );
          }

          return ErrorStateView(
            message: state.message,
            onRetry: () => context.read<ReaderCubit>().retry(),
          );
        }

        if (state is ReaderSuccess) {
          return Column(
            children: [
              Expanded(
                child: ReadingTextCard(
                  reading: state.reading,
                  highlightedWordIndex: state.highlightedWordIndex,
                ),
              ),
              const SpeechControlsBar(),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class PermissionDeniedView extends StatelessWidget {
  const PermissionDeniedView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.no_photography_outlined,
                size: AppSizes.iconExtraLarge,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: AppSizes.paddingMedium),
              Text(
                AppStrings.cameraPermissionTitle,
                style: theme.textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.paddingMedium),
              Text(
                AppStrings.cameraPermissionMessage,
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.paddingLarge),
              ElevatedButton.icon(
                onPressed: kIsWeb ? null : () => openAppSettings(),
                icon: const Icon(Icons.settings_rounded),
                label: const Text(AppStrings.openSettings),
              ),
              const SizedBox(height: AppSizes.paddingSmall),
              TextButton(
                onPressed: onRetry,
                child: const Text(AppStrings.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CameraPreviewArea extends StatelessWidget {
  const CameraPreviewArea({super.key, required this.state});

  final ReaderCamera state;

  @override
  Widget build(BuildContext context) {
    final cameraService = getIt<CameraService>();
    final showLiveFeed = !state.isInitializing && cameraService.isInitialized;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (showLiveFeed)
          cameraService.buildPreview()
        else
          Container(color: Colors.black),

        if (showLiveFeed) const _ScanFrame(),

        SafeArea(
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingMedium),
              child: _HintChip(
                label:
                    state.isInitializing
                        ? AppStrings.cameraInitializing
                        : AppStrings.holdSteady,
              ),
            ),
          ),
        ),

        if (state.isTorchAvailable && !state.isInitializing)
          Align(
            alignment: AlignmentDirectional.topStart,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingMedium),
              child: _TorchButton(isTorchOn: state.isTorchOn),
            ),
          ),

        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.paddingExtraLarge),
            child: _CaptureButton(enabled: !state.isInitializing),
          ),
        ),
      ],
    );
  }
}

class _ScanFrame extends StatelessWidget {
  const _ScanFrame();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Container(
        width: 280,
        height: 280,
        decoration: ShapeDecoration(
          shape: _ScanFrameBorder(
            color: theme.colorScheme.primary,
            cornerLength: AppSizes.scanFrameCornerLength,
            strokeWidth: AppSizes.scanFrameBorderWidth,
          ),
        ),
      ),
    );
  }
}

class _ScanFrameBorder extends OutlinedBorder {
  const _ScanFrameBorder({
    required this.color,
    required this.cornerLength,
    required this.strokeWidth,
  });

  final Color color;
  final double cornerLength;
  final double strokeWidth;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(strokeWidth);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(rect);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(rect);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;

    final corners = <List<Offset>>[
      [
        rect.topLeft,
        Offset(rect.left + cornerLength, rect.top),
        rect.topLeft,
        Offset(rect.left, rect.top + cornerLength),
      ],
      [
        rect.topRight,
        Offset(rect.right - cornerLength, rect.top),
        rect.topRight,
        Offset(rect.right, rect.top + cornerLength),
      ],
      [
        rect.bottomLeft,
        Offset(rect.left + cornerLength, rect.bottom),
        rect.bottomLeft,
        Offset(rect.left, rect.bottom - cornerLength),
      ],
      [
        rect.bottomRight,
        Offset(rect.right - cornerLength, rect.bottom),
        rect.bottomRight,
        Offset(rect.right, rect.bottom - cornerLength),
      ],
    ];

    for (final corner in corners) {
      canvas.drawLine(corner[0], corner[1], paint);
      canvas.drawLine(corner[0], corner[2], paint);
    }
  }

  @override
  ShapeBorder scale(double t) {
    return _ScanFrameBorder(
      color: color,
      cornerLength: cornerLength * t,
      strokeWidth: strokeWidth * t,
    );
  }

  @override
  OutlinedBorder copyWith({BorderSide? side}) {
    return _ScanFrameBorder(
      color: side?.color ?? color,
      cornerLength: cornerLength,
      strokeWidth: side?.width ?? strokeWidth,
    );
  }
}

class _HintChip extends StatelessWidget {
  const _HintChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingMedium,
          vertical: AppSizes.paddingSmall,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppSizes.radiusCircular),
        ),
        child: Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}

class _TorchButton extends StatelessWidget {
  const _TorchButton({required this.isTorchOn});

  final bool isTorchOn;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: isTorchOn ? AppStrings.torchOff : AppStrings.torchOn,
      child: FloatingActionButton.small(
        heroTag: 'torch_button',
        backgroundColor:
            isTorchOn ? Theme.of(context).colorScheme.primary : Colors.black54,
        foregroundColor: Colors.white,
        onPressed: () => context.read<ReaderCubit>().toggleTorch(),
        child: Icon(
          isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
        ),
      ),
    );
  }
}

class _CaptureButton extends StatelessWidget {
  const _CaptureButton({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      label: AppStrings.capture,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.4,
        child: SizedBox(
          width: AppSizes.captureButtonSize,
          height: AppSizes.captureButtonSize,
          child: FloatingActionButton(
            heroTag: 'capture_button',
            backgroundColor: Colors.white,
            shape: const CircleBorder(),
            onPressed:
                enabled
                    ? () => context.read<ReaderCubit>().captureReading()
                    : null,
            child: Container(
              width: AppSizes.captureButtonInnerSize,
              height: AppSizes.captureButtonInnerSize,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NewReadingButton extends StatelessWidget {
  const _NewReadingButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderCubit, ReaderState>(
      buildWhen:
          (previous, current) =>
              previous is ReaderSuccess != (current is ReaderSuccess),
      builder: (context, state) {
        final hasReading = state is ReaderSuccess;

        if (!hasReading) return const SizedBox.shrink();

        return IconButton(
          tooltip: AppStrings.newReading,
          onPressed: () => context.read<ReaderCubit>().startNewReading(),
          icon: const Icon(Icons.photo_camera_outlined),
        );
      },
    );
  }
}

class _SaveReadingButton extends StatelessWidget {
  const _SaveReadingButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderCubit, ReaderState>(
      buildWhen: (previous, current) {
        if (previous is ReaderSuccess != (current is ReaderSuccess)) {
          return true;
        }

        final wasSaving = previous is ReaderSuccess ? previous.isSaving : false;
        final isSaving = current is ReaderSuccess ? current.isSaving : false;

        return wasSaving != isSaving;
      },
      builder: (context, state) {
        if (state is! ReaderSuccess) return const SizedBox.shrink();

        final isSaving = state.isSaving;

        return IconButton(
          tooltip: AppStrings.saveReading,
          onPressed:
              isSaving
                  ? null
                  : () => context.read<ReaderCubit>().saveToHistory(),
          icon:
              isSaving
                  ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : const Icon(Icons.bookmark_add_outlined),
        );
      },
    );
  }
}
