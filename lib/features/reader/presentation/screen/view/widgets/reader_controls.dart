part of '../reader_view.dart';

class _TorchButton extends StatelessWidget {
  const _TorchButton({required this.isTorchOn});

  final bool isTorchOn;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return Semantics(
      button: true,
      label: isTorchOn ? strings.torchOff : strings.torchOn,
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

class _PickImageButton extends StatelessWidget {
  const _PickImageButton({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).pickImage;

    return Semantics(
      button: true,
      label: label,
      enabled: enabled,
      child: Tooltip(
        message: label,
        child: FloatingActionButton(
          heroTag: 'pick_image_button',
          backgroundColor: Colors.black54,
          foregroundColor: Colors.white,
          onPressed:
              enabled ? () => context.read<ReaderCubit>().pickReading() : null,
          child: const Icon(Icons.photo_library_rounded),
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
      label: AppLocalizations.of(context).capture,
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
