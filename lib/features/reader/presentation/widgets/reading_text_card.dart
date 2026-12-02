import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_colors.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/constants/text_style.dart';
import 'package:with_you/core/utils/reading_language_detector.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_cubit.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_state.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

import '../../domain/entities/reading.dart';

class ReadingTextCard extends StatelessWidget {
  const ReadingTextCard({super.key, required this.reading});

  final Reading reading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final highlightColor = context.select(
      (SettingsCubit cubit) =>
          AppColors.highlightPalette[cubit
              .state
              .displaySettings
              .highlightColorIndex
              .clamp(0, AppColors.highlightPalette.length - 1)],
    );

    final direction = ReadingLanguageDetector.resolveDirection(
      reading.language,
      fallback: Directionality.of(context),
    );

    final paragraphs = _splitParagraphs(reading.text);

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < paragraphs.length; i++) ...[
                        if (i > 0)
                          const SizedBox(height: AppSizes.paddingMedium),
                        _HighlightedParagraph(
                          text: paragraphs[i].text,
                          startIndex: paragraphs[i].startIndex,
                          endIndex: paragraphs[i].endIndex,
                          direction: direction,
                          highlightColor: highlightColor,
                          textColor: theme.colorScheme.onSurface,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_ParagraphRange> _splitParagraphs(String text) {
    final blocks =
        text
            .split(RegExp(r'\n\s*\n'))
            .map((block) => block.trim())
            .where((block) => block.isNotEmpty)
            .toList();

    final paragraphs = <_ParagraphRange>[];
    var wordIndex = 0;

    for (final block in blocks) {
      final wordCount = _wordsOf(block).length;

      paragraphs.add(
        _ParagraphRange(
          text: block,
          startIndex: wordIndex,
          endIndex: wordIndex + wordCount,
        ),
      );

      wordIndex += wordCount;
    }

    return paragraphs;
  }

  static List<String> _wordsOf(String text) {
    return text.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
  }
}

class _ParagraphRange {
  const _ParagraphRange({
    required this.text,
    required this.startIndex,
    required this.endIndex,
  });

  final String text;

  final int startIndex;

  final int endIndex;
}

class _HighlightedParagraph extends StatelessWidget {
  const _HighlightedParagraph({
    required this.text,
    required this.startIndex,
    required this.endIndex,
    required this.direction,
    required this.highlightColor,
    required this.textColor,
  });

  final String text;

  final int startIndex;

  final int endIndex;

  final TextDirection direction;

  final Color highlightColor;

  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ReaderCubit, ReaderState, int>(
      selector: (state) {
        if (state is! ReaderSuccess) return -1;

        final index = state.highlightedWordIndex;

        if (index < startIndex || index >= endIndex) return -1;

        return index;
      },
      builder: (context, highlightedWordIndex) {
        final words = ReadingTextCard._wordsOf(text);

        return Text.rich(
          textAlign: TextAlign.justify,
          textDirection: direction,
          TextSpan(
            children: [
              for (var i = 0; i < words.length; i++)
                TextSpan(
                  text: '${words[i]} ',
                  style: AppTextStyles.readerText.copyWith(
                    color:
                        startIndex + i == highlightedWordIndex
                            ? highlightColor
                            : textColor,
                    fontWeight:
                        startIndex + i == highlightedWordIndex
                            ? FontWeight.w700
                            : FontWeight.w500,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ReadingMetaBar extends StatelessWidget {
  const _ReadingMetaBar({required this.reading});

  final Reading reading;

  String _languageLabel(AppLocalizations strings) {
    switch (reading.language) {
      case ReadingLanguage.arabic:
        return strings.languageArabic;
      case ReadingLanguage.english:
        return strings.languageEnglish;
      case ReadingLanguage.mixed:
        return strings.languageMixed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context);

    return Row(
      children: [
        Icon(
          Icons.document_scanner_outlined,
          size: AppSizes.iconSmall,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSizes.paddingSmall),
        Text(
          strings.readingMeta(_languageLabel(strings), reading.wordCount),
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
