import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_state.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class SpeechSettingsSection extends StatelessWidget {
  const SpeechSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.record_voice_over_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSizes.paddingSmall),
                Text(
                  strings.settingsSpeechSection,
                  style: theme.textTheme.displaySmall,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingMedium),
            BlocBuilder<SettingsCubit, SettingsState>(
              buildWhen:
                  (previous, current) =>
                      previous.speechRate != current.speechRate,
              builder: (context, state) {
                return _SettingSlider(
                  label: strings.speechRate,
                  value: state.speechRate,
                  semanticLabel: strings.speechRateSemanticLabel(
                    state.speechRate.toStringAsFixed(1),
                  ),
                  onChanged:
                      (value) =>
                          context.read<SettingsCubit>().updateSpeechRate(value),
                );
              },
            ),
            const SizedBox(height: AppSizes.paddingLarge),
            BlocBuilder<SettingsCubit, SettingsState>(
              buildWhen:
                  (previous, current) =>
                      previous.speechPitch != current.speechPitch,
              builder: (context, state) {
                return _SettingSlider(
                  label: strings.speechPitch,
                  value: state.speechPitch,
                  semanticLabel: strings.speechPitchSemanticLabel(
                    state.speechPitch.toStringAsFixed(1),
                  ),
                  onChanged:
                      (value) => context
                          .read<SettingsCubit>()
                          .updateSpeechPitch(value),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingSlider extends StatelessWidget {
  const _SettingSlider({
    required this.label,
    required this.value,
    required this.semanticLabel,
    required this.onChanged,
  });

  final String label;

  final double value;

  final String semanticLabel;

  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: semanticLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: theme.textTheme.bodyLarge),
              Text(
                value.toStringAsFixed(1),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          Slider(
            value: value.clamp(0.5, 1.5),
            min: 0.5,
            max: 1.5,
            divisions: 10,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
