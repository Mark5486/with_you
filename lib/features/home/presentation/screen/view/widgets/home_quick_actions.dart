part of '../home_screen.dart';

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).quickActions,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSizes.paddingSmall,
        runSpacing: AppSizes.paddingSmall,
        children: [
          _QuickActionChip(
            icon: Icons.history_rounded,
            label: AppLocalizations.of(context).history,
            onTap: () => HomeView._openRoute(context, AppRoutes.history),
          ),
          _QuickActionChip(
            icon: Icons.keyboard_rounded,
            label: AppLocalizations.of(context).readPastedText,
            onTap: () => HomeView._openRoute(context, AppRoutes.pastedText),
          ),
          _QuickActionChip(
            icon: Icons.tune_rounded,
            label: AppLocalizations.of(context).settings,
            onTap: () => HomeView._openRoute(context, AppRoutes.settings),
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;

  final String label;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusCircular),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingLarge,
            vertical: AppSizes.paddingSmall,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusCircular),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: AppSizes.iconSmall,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
