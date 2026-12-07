import 'package:flutter/material.dart';
import 'package:with_you/core/constants/app_sizes.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.icon,
    required this.title,
    required this.children,
    super.key,
  });

  final IconData icon;

  final String title;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: AppSizes.paddingSmall),
                Text(title, style: theme.textTheme.displaySmall),
              ],
            ),
            const SizedBox(height: AppSizes.paddingMedium),
            ...children,
          ],
        ),
      ),
    );
  }
}
