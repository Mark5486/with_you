import 'package:flutter/material.dart';

import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/constants/app_strings.dart';
import 'package:with_you/core/constants/text_style.dart';

import '../../domain/entities/reading.dart';




class ReadingTextCard extends StatelessWidget {
  const ReadingTextCard({
    super.key,
    required this.reading,
    required this.highlightedWordIndex,
  });

  final Reading reading;

  final int highlightedWordIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final words =
        reading.text
            .trim()
            .split(RegExp(r'\s+'))
            .where((word) => word.isNotEmpty)
            .toList();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.readerMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ReadingMetaBar(reading: reading),
              const SizedBox(height: AppSizes.paddingMedium),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingLarge),
                  child:
                      words.isEmpty
                          ? const SizedBox.shrink()
                          : Text.rich(
                              textAlign: TextAlign.justify,
                              TextSpan(
                                children: [
                                  for (var i = 0; i < words.length; i++)
                                    TextSpan(
                                      text: '${words[i]} ',
                                      style: AppTextStyles.readerText.copyWith(
                                        color:
                                            i == highlightedWordIndex
                                                ? theme.colorScheme.primary
                                                : theme.colorScheme.onSurface,
                                        fontWeight:
                                            i == highlightedWordIndex
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadingMetaBar extends StatelessWidget {
  const _ReadingMetaBar({required this.reading});

  final Reading reading;

  String get _languageLabel {
    switch (reading.language) {
      case ReadingLanguage.arabic:
        return AppStrings.languageArabic;
      case ReadingLanguage.english:
        return AppStrings.languageEnglish;
      case ReadingLanguage.mixed:
        return AppStrings.languageMixed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.document_scanner_outlined,
          size: AppSizes.iconSmall,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSizes.paddingSmall),
        Text(
          AppStrings.readingMeta(_languageLabel, reading.wordCount),
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
