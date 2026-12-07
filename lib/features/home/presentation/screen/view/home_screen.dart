import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/widgets/centered_content.dart';
import 'package:with_you/core/widgets/error_state_view.dart';
import 'package:with_you/features/home/domain/entities/reading_summary.dart';
import 'package:with_you/features/home/presentation/cubit/home_cubit.dart';
import 'package:with_you/features/home/presentation/cubit/home_state.dart';
import 'package:with_you/features/home/presentation/widgets/last_reading_card.dart';
import 'package:with_you/features/home/presentation/widgets/read_button.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

part 'widgets/home_hero.dart';
part 'widgets/home_quick_actions.dart';
part 'widgets/home_empty_state.dart';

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
    return CenteredContent(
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
    );
  }
}
