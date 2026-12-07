import 'package:flutter/material.dart';
import 'package:with_you/core/constants/app_colors.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/utils/date_formatter.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class ReadingHistoryCard extends StatelessWidget {
  const ReadingHistoryCard({
    super.key,
    required this.reading,
    required this.onDelete,
    required this.onTogglePin,
  });

  final Reading reading;

  final VoidCallback onDelete;

  final VoidCallback onTogglePin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context);

    return Semantics(
      button: true,
      label: reading.preview,
      child: Dismissible(
        key: ValueKey('reading_${reading.id}'),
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          reading.preview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: reading.isPinned ? strings.unpin : strings.pin,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          reading.isPinned
                              ? Icons.push_pin_rounded
                              : Icons.push_pin_outlined,
                          color:
                              reading.isPinned
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                        ),
                        onPressed: onTogglePin,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.paddingSmall),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: AppSizes.icon14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSizes.paddingExtraSmall),
                      Text(
                        _formattedDate(context, strings),
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(width: AppSizes.paddingMedium),
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: AppSizes.icon14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSizes.paddingExtraSmall),
                      Text(
                        strings.wordCountLabel(reading.wordCount),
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

  String _formattedDate(BuildContext context, AppLocalizations strings) {
    if (AppDateFormatter.isSameDay(reading.capturedAt, DateTime.now())) {
      return strings.today;
    }

    return AppDateFormatter.shortDate(context, reading.capturedAt);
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
