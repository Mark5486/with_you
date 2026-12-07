import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/utils/date_formatter.dart';
import 'package:with_you/features/home/presentation/cubit/home_cubit.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

import '../../domain/entities/reading_summary.dart';

class LastReadingCard extends StatelessWidget {
  const LastReadingCard({super.key, required this.summary});

  final ReadingSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.schedule_rounded,
              size: AppSizes.iconSmall,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSizes.paddingExtraSmall),
            Text(
              AppLocalizations.of(context).lastReading,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.paddingSmall),
        Semantics(
          button: true,
          label:
              '${AppLocalizations.of(context).lastReading}: ${summary.preview}',
          child: Card(
            margin: EdgeInsets.zero,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
              onTap: () async {
                await Navigator.pushNamed(
                  context,
                  AppRoutes.reader,
                  arguments: summary.id,
                );

                if (!context.mounted) return;

                await context.read<HomeCubit>().refreshLastReading();
              },
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.paddingLarge),
                child: Row(
                  children: [
                    Container(
                      width: AppSizes.avatarMedium,
                      height: AppSizes.avatarMedium,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.12,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.article_outlined,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppSizes.paddingMedium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            summary.preview,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: AppSizes.paddingExtraSmall),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: AppSizes.icon12,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: AppSizes.paddingExtraSmall),
                              Text(
                                _formattedDate(context),
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(width: AppSizes.paddingSmall),
                              Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: AppSizes.icon12,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: AppSizes.paddingExtraSmall),
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).wordCountLabel(summary.wordCount),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSizes.paddingSmall),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _formattedDate(BuildContext context) {
    if (summary.isToday) return AppLocalizations.of(context).today;

    return AppDateFormatter.shortDate(context, summary.capturedAt);
  }
}
