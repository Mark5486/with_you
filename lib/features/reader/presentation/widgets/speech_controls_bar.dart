import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_state.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

import '../cubit/reader_cubit.dart';

class SpeechControlsBar extends StatelessWidget {
  const SpeechControlsBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderCubit, ReaderState>(
      buildWhen:
          (previous, current) =>
              previous.runtimeType != current.runtimeType ||
              (previous is ReaderSuccess && current is ReaderSuccess
                  ? previous.ttsState != current.ttsState
                  : false),
      builder: (context, state) {
        if (state is! ReaderSuccess) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingLarge,
            vertical: AppSizes.paddingMedium,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.08),
                blurRadius: AppSizes.elevationMedium,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.readerMaxWidth,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ControlButton(
                      icon: Icons.stop,
                      label: AppLocalizations.of(context).stopSpeaking,
                      onPressed:
                          () => context.read<ReaderCubit>().stopSpeaking(),
                    ),
                    _PlayPauseButton(
                      ttsState: state.ttsState,
                      onPressed:
                          () => context.read<ReaderCubit>().togglePlayPause(),
                    ),
                    _ControlButton(
                      icon: Icons.replay,
                      label: AppLocalizations.of(context).repeatReading,
                      onPressed: () => context.read<ReaderCubit>().speak(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;

  final String label;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: IconButton(
        tooltip: label,
        iconSize: AppSizes.iconLarge,
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton({required this.ttsState, required this.onPressed});

  final TtsPlaybackState ttsState;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final isSpeaking = ttsState == TtsPlaybackState.speaking;

    final label =
        isSpeaking
            ? strings.pauseSpeaking
            : (ttsState == TtsPlaybackState.paused
                ? strings.resumeSpeaking
                : strings.playSpeaking);

    return Semantics(
      button: true,
      label: label,
      child: FloatingActionButton.large(
        heroTag: 'play_pause_button',
        onPressed: onPressed,
        child: AnimatedSwitcher(
          duration: AppSizes.animNormal,
          child: Icon(
            isSpeaking ? Icons.pause : Icons.play_arrow,
            key: ValueKey(isSpeaking),
            size: AppSizes.iconExtraLarge,
          ),
        ),
      ),
    );
  }
}
