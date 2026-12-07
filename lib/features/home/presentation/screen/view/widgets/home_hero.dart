part of '../home_screen.dart';

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final strings = AppLocalizations.of(context);

    final readyHint =
        kIsWeb ? strings.homeReadyHintFirstRun : strings.homeReadyHintOffline;

    return Column(
      children: [
        TweenAnimationBuilder<double>(
          duration: AppSizes.animSlow,
          curve: Curves.easeOutBack,
          tween: Tween(begin: 0, end: 1),
          builder: (context, value, child) {
            final clamped = value.clamp(0.0, 1.0);

            return Transform.scale(
              scale: 0.6 + (0.4 * clamped),
              child: Opacity(opacity: clamped, child: child),
            );
          },
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.30),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.remove_red_eye_rounded,
              size: AppSizes.iconExtraLarge + 12,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.paddingMedium),
        Text(
          strings.appTagline,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSizes.paddingExtraSmall),
        Text(
          readyHint,
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
