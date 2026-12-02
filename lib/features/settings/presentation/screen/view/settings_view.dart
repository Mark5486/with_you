import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_state.dart';
import 'package:with_you/features/settings/presentation/screen/widgets/display_settings_section.dart';
import 'package:with_you/features/settings/presentation/screen/widgets/speech_settings_section.dart';
import 'package:with_you/features/settings/presentation/screen/widgets/voice_availability_hint.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: _shouldShowError,
      listener: _showError,
      child: Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context).settings)),
        body: const SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(AppSizes.paddingLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VoiceAvailabilityHint(),
                SizedBox(height: AppSizes.paddingLarge),
                SpeechSettingsSection(),
                SizedBox(height: AppSizes.paddingLarge),
                DisplaySettingsSection(),
                SizedBox(height: AppSizes.paddingLarge),
                _PreviewButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _shouldShowError(SettingsState previous, SettingsState current) {
    return current.error != null && current.error != previous.error;
  }

  void _showError(BuildContext context, SettingsState state) {
    final message = state.error;

    if (message == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }
}

class _PreviewButton extends StatelessWidget {
  const _PreviewButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen:
          (previous, current) => previous.isUpdating != current.isUpdating,
      builder: (context, state) {
        return OutlinedButton.icon(
          onPressed:
              () => context.read<SettingsCubit>().previewCurrentSettings(
                text: AppLocalizations.of(context).settingsPreviewSpeechText,
              ),
          icon: const Icon(Icons.volume_up_rounded),
          label: Text(AppLocalizations.of(context).settingsPreview),
        );
      },
    );
  }
}
