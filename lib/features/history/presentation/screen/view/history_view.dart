import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/constants/app_strings.dart';
import 'package:with_you/core/widgets/error_state_view.dart';
import 'package:with_you/features/history/presentation/cubit/history_cubit.dart';
import 'package:with_you/features/history/presentation/cubit/history_state.dart';

import '../widgets/history_empty_state.dart';
import '../widgets/reading_history_card.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<HistoryCubit, HistoryState>(
      listenWhen: _shouldShowError,
      listener: _showError,
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.history)),
        body: const SafeArea(child: _HistoryBody()),
      ),
    );
  }



  bool _shouldShowError(HistoryState previous, HistoryState current) {
    if (current is! HistoryLoaded) return false;

    final previousError = previous is HistoryLoaded ? previous.error : null;

    return current.error != null && current.error != previousError;
  }

  void _showError(BuildContext context, HistoryState state) {
    if (state is! HistoryLoaded) return;

    final message = state.error;
    if (message == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

class _HistoryBody extends StatelessWidget {
  const _HistoryBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, state) {
        if (state is HistoryLoading || state is HistoryInitial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is HistoryLoaded) {
          if (state.isEmpty) {
            return const HistoryEmptyState();
          }

          return _HistoryList(state: state);
        }

        if (state is HistoryError) {
          return ErrorStateView(
            message: state.message,
            onRetry: () => context.read<HistoryCubit>().refresh(),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}



class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.state});

  final HistoryLoaded state;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      itemCount: state.readings.length,
      separatorBuilder:
          (_, __) => const SizedBox(height: AppSizes.paddingSmall),
      itemBuilder: (context, index) {
        final reading = state.readings[index];

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ReadingHistoryCard(
              key: ValueKey('reading_${reading.id}_${state.revision}'),
              reading: reading,
              onDelete:
                  () => context.read<HistoryCubit>().deleteReading(reading.id),
            ),
          ),
        );
      },
    );
  }
}
