part of '../reader_view.dart';

class _ReaderBody extends StatelessWidget {
  const _ReaderBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderCubit, ReaderState>(
      buildWhen: (previous, current) {
        if (previous.runtimeType != current.runtimeType) return true;

        if (previous is ReaderSuccess && current is ReaderSuccess) {
          return previous.reading != current.reading ||
              previous.isSaving != current.isSaving;
        }

        if (previous is ReaderCamera && current is ReaderCamera) {
          return previous != current;
        }

        return false;
      },
      builder: (context, state) {
        if (state is ReaderCamera) {
          return CameraPreviewArea(state: state);
        }

        if (state is ReaderLoading || state is ReaderInitial) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppSizes.paddingMedium),
                Text(AppLocalizations.of(context).recognizing),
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
              Expanded(child: ReadingTextCard(reading: state.reading)),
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
    final strings = AppLocalizations.of(context);

    return CenteredContent(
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
            strings.cameraPermissionTitle,
            style: theme.textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          Text(
            strings.cameraPermissionMessage,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.paddingLarge),
          if (!kIsWeb)
            ElevatedButton.icon(
              onPressed: () => openAppSettings(),
              icon: const Icon(Icons.settings_rounded),
              label: Text(strings.openSettings),
            ),
          const SizedBox(height: AppSizes.paddingSmall),
          TextButton(onPressed: onRetry, child: Text(strings.retry)),
        ],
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
    final preview = state.isInitializing ? null : cameraService.buildPreview();
    final strings = AppLocalizations.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (preview != null) preview else Container(color: Colors.black),

        if (preview != null) const _ScanFrame(),

        SafeArea(
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingMedium),
              child: _HintChip(
                label:
                    state.isInitializing
                        ? strings.cameraInitializing
                        : strings.holdSteady,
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

        Align(
          alignment: AlignmentDirectional.bottomStart,
          child: Padding(
            padding: const EdgeInsets.only(
              left: AppSizes.paddingMedium,
              right: AppSizes.paddingMedium,
              bottom: AppSizes.paddingExtraLarge,
            ),
            child: _PickImageButton(enabled: !state.isInitializing),
          ),
        ),
      ],
    );
  }
}
