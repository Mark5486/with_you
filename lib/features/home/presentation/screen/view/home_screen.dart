import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/widgets/error_state_view.dart';
import 'package:with_you/features/home/domain/entities/reading_summary.dart';
import 'package:with_you/features/home/presentation/cubit/home_cubit.dart';
import 'package:with_you/features/home/presentation/cubit/home_state.dart';
import 'package:with_you/features/home/presentation/widgets/last_reading_card.dart';
import 'package:with_you/features/home/presentation/widgets/read_button.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).appName),
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context).history,
            icon: const Icon(Icons.history_rounded),
            onPressed: () => _openRoute(context, AppRoutes.history),
          ),
          const SizedBox(width: AppSizes.paddingSmall),
          IconButton(
            tooltip: AppLocalizations.of(context).settings,
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => _openRoute(context, AppRoutes.settings),
          ),
        ],
      ),
      body: const SafeArea(child: _HomeBody()),
    );
  }

  static Future<void> _openRoute(
    BuildContext context,
    String route, {
    Object? arguments,
  }) async {
    await Navigator.pushNamed(context, route, arguments: arguments);

    if (!context.mounted) return;

    await context.read<HomeCubit>().refreshLastReading();
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading || state is HomeInitial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is HomeError) {
          return ErrorStateView(
            message: state.message,
            onRetry: () => context.read<HomeCubit>().refreshLastReading(),
          );
        }

        if (state is HomeLoaded) {
          return _HomeContent(lastReading: state.lastReading);
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.lastReading});

  final ReadingSummary? lastReading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _HeroSection(),
              const SizedBox(height: AppSizes.paddingExtraLarge),
              const ReadButton(),
              const SizedBox(height: AppSizes.paddingLarge),
              const _QuickActions(),
              const SizedBox(height: AppSizes.paddingExtraLarge),
              if (lastReading != null)
                LastReadingCard(summary: lastReading!)
              else
                const _EmptyState(),
            ],
          ),
        ),
      ),
    );
  }
}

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

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: AppLocalizations.of(context).homeFirstTimeHint,
      child: Container(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.4,
          ),
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
          border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
        ),
        child: Row(
          children: [
            Icon(
              Icons.lightbulb_outline_rounded,
              color: theme.colorScheme.onSurfaceVariant,
              size: AppSizes.iconLarge,
            ),
            const SizedBox(width: AppSizes.paddingMedium),
            Expanded(
              child: Text(
                AppLocalizations.of(context).homeFirstTimeHint,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.start,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
