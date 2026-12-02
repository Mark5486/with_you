import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_state.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class VoiceAvailabilityHint extends StatefulWidget {
  const VoiceAvailabilityHint({super.key});

  @override
  State<VoiceAvailabilityHint> createState() => _VoiceAvailabilityHintState();
}

class _VoiceAvailabilityHintState extends State<VoiceAvailabilityHint> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SettingsCubit>().checkArabicVoiceAvailability();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen:
          (previous, current) =>
              previous.arabicVoiceAvailable != current.arabicVoiceAvailable,
      builder: (context, state) {
        if (state.arabicVoiceAvailable ?? true) {
          return const SizedBox.shrink();
        }

        final theme = Theme.of(context);
        final strings = AppLocalizations.of(context);

        return Card(
          color: theme.colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.download_for_offline_outlined,
                      color: theme.colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: AppSizes.paddingSmall),
                    Expanded(
                      child: Text(
                        strings.arabicVoiceMissingTitle,
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.paddingMedium),
                Text(
                  strings.arabicVoiceMissingMessage,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
