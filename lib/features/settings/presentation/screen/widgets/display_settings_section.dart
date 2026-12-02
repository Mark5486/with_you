import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_colors.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_state.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class DisplaySettingsSection extends StatelessWidget {
  const DisplaySettingsSection({super.key});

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
                  Icons.accessibility_new_rounded,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSizes.paddingSmall),
                Text(
                  strings.settingsDisplaySection,
                  style: theme.textTheme.displaySmall,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingMedium),
            BlocBuilder<SettingsCubit, SettingsState>(
              buildWhen:
                  (previous, current) =>
                      previous.displaySettings != current.displaySettings,
              builder: (context, state) {
                final display = state.displaySettings;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(strings.appLanguage, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: AppSizes.paddingSmall),
                    Wrap(
                      spacing: AppSizes.paddingSmall,
                      children: [
                        _LanguageChip(
                          label: strings.languageSystem,
                          selected: display.languageCode.isEmpty,
                          onSelected:
                              () => context
                                  .read<SettingsCubit>()
                                  .updateLanguage(''),
                        ),
                        _LanguageChip(
                          label: strings.languageArabic,
                          selected: display.languageCode == 'ar',
                          onSelected:
                              () => context
                                  .read<SettingsCubit>()
                                  .updateLanguage('ar'),
                        ),
                        _LanguageChip(
                          label: strings.languageEnglish,
                          selected: display.languageCode == 'en',
                          onSelected:
                              () => context
                                  .read<SettingsCubit>()
                                  .updateLanguage('en'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.paddingMedium),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.largeFont),
                      value: display.largeFont,
                      onChanged:
                          (value) => context
                              .read<SettingsCubit>()
                              .toggleLargeFont(value),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.highContrast),
                      value: display.highContrast,
                      onChanged:
                          (value) => context
                              .read<SettingsCubit>()
                              .toggleHighContrast(value),
                    ),
                    const SizedBox(height: AppSizes.paddingSmall),
                    Text(
                      strings.highlightColor,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSizes.paddingSmall),
                    Wrap(
                      spacing: AppSizes.paddingSmall,
                      children: [
                        for (
                          var i = 0;
                          i < AppColors.highlightPalette.length;
                          i++
                        )
                          _HighlightColorDot(
                            color: AppColors.highlightPalette[i],
                            selected: display.highlightColorIndex == i,
                            onSelected:
                                () => context
                                    .read<SettingsCubit>()
                                    .updateHighlightColor(i),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;

  final bool selected;

  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _HighlightColorDot extends StatelessWidget {
  const _HighlightColorDot({
    required this.color,
    required this.selected,
    required this.onSelected,
  });

  final Color color;

  final bool selected;

  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusCircular),
        onTap: onSelected,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color:
                  selected
                      ? Theme.of(context).colorScheme.onSurface
                      : Colors.transparent,
              width: 3,
            ),
          ),
          child:
              selected
                  ? const Icon(Icons.check_rounded, color: Colors.white)
                  : null,
        ),
      ),
    );
  }
}
