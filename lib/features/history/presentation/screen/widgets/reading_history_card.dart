import 'package:flutter/material.dart';
import 'package:with_you/core/constants/app_colors.dart';
import 'package:with_you/core/constants/app_routes.dart';

import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/constants/app_strings.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';

class ReadingHistoryCard extends StatelessWidget {
  const ReadingHistoryCard({
    super.key,
    required this.reading,
    required this.onDelete,
  });

  final Reading reading;

  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      label: '${AppStrings.lastReading}: ${reading.preview}',
      child: Dismissible(
        key: ValueKey('reading_${reading.id}'),
        direction: DismissDirection.horizontal,
        onDismissed: (_) => onDelete(),
        background: _dismissBackground(
          color: AppColors.error,
          icon: Icons.delete_outline_rounded,
          alignment: Alignment.centerLeft,
        ),
        secondaryBackground: _dismissBackground(
          color: AppColors.error,
          icon: Icons.delete_outline_rounded,
          alignment: Alignment.centerRight,
        ),
        child: Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
            onTap:
                () => Navigator.pushNamed(
                  context,
                  AppRoutes.reader,
                  arguments: reading.id,
                ),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reading.preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSizes.paddingSmall),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSizes.paddingExtraSmall),
                      Text(_formattedDate, style: theme.textTheme.bodySmall),
                      const SizedBox(width: AppSizes.paddingMedium),
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSizes.paddingExtraSmall),
                      Text(
                        '${reading.wordCount} ${AppStrings.words}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _formattedDate {
    final now = DateTime.now();
    final isToday =
        reading.capturedAt.year == now.year &&
        reading.capturedAt.month == now.month &&
        reading.capturedAt.day == now.day;

    if (isToday) return AppStrings.today;

    return '${reading.capturedAt.day}/${reading.capturedAt.month}/${reading.capturedAt.year}';
  }

  Widget _dismissBackground({
    required Color color,
    required IconData icon,
    required Alignment alignment,
  }) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      ),
      child: Icon(icon, color: color),
    );
  }
}
