import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/utils/history_export_builder.dart';
import 'package:with_you/core/widgets/error_state_view.dart';
import 'package:with_you/features/history/presentation/cubit/history_cubit.dart';
import 'package:with_you/features/history/presentation/cubit/history_state.dart';
import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

import '../widgets/history_empty_state.dart';
import '../widgets/reading_history_card.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<HistoryCubit, HistoryState>(
      listenWhen: _shouldListen,
      listener: _onStateChanged,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).history),
          actions: const [_ExportHistoryButton()],
        ),
        body: const SafeArea(
          child: Column(
            children: [_HistorySearchBar(), Expanded(child: _HistoryBody())],
          ),
        ),
      ),
    );
  }

  bool _shouldListen(HistoryState previous, HistoryState current) {
    if (current is! HistoryLoaded) return false;

    final previousLoaded = previous is HistoryLoaded ? previous : null;

    final errorChanged =
        current.error != null && current.error != previousLoaded?.error;

    final deletedChanged =
        current.lastDeleted != null &&
        current.lastDeleted?.id != previousLoaded?.lastDeleted?.id;

    return errorChanged || deletedChanged;
  }

  void _onStateChanged(BuildContext context, HistoryState state) {
    if (state is! HistoryLoaded) return;

    final message = state.error;
    final deleted = state.lastDeleted;
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
        );
      return;
    }

    if (deleted == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.readingDeleted),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: strings.undo,
            onPressed: () => context.read<HistoryCubit>().undoDelete(),
          ),
        ),
      );
  }
}

class _HistorySearchBar extends StatelessWidget {
  const _HistorySearchBar();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.paddingMedium,
        AppSizes.paddingSmall,
        AppSizes.paddingMedium,
        0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: BlocBuilder<HistoryCubit, HistoryState>(
            buildWhen: (previous, current) {
              final previousQuery =
                  previous is HistoryLoaded ? previous.searchQuery : '';
              final currentQuery =
                  current is HistoryLoaded ? current.searchQuery : '';

              return (previousQuery.isEmpty) != (currentQuery.isEmpty);
            },
            builder: (context, state) {
              final hasQuery =
                  state is HistoryLoaded && state.searchQuery.isNotEmpty;

              return TextField(
                onChanged:
                    (query) =>
                        context.read<HistoryCubit>().updateSearchQuery(query),
                decoration: InputDecoration(
                  hintText: strings.searchHistory,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon:
                      hasQuery
                          ? IconButton(
                            tooltip: strings.cancel,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              context.read<HistoryCubit>().updateSearchQuery(
                                '',
                              );

                              FocusScope.of(context).unfocus();
                            },
                          )
                          : null,
                ),
              );
            },
          ),
        ),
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

          final visible = state.visibleReadings;

          if (visible.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.paddingLarge),
                child: Text(
                  AppLocalizations.of(context).noSearchResults,
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return _HistoryList(state: state, visible: visible);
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
  const _HistoryList({required this.state, required this.visible});

  final HistoryLoaded state;

  final List<Reading> visible;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      itemCount: visible.length,
      separatorBuilder:
          (_, __) => const SizedBox(height: AppSizes.paddingSmall),
      itemBuilder: (context, index) {
        final reading = visible[index];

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
              onTogglePin:
                  () => context.read<HistoryCubit>().togglePin(reading.id),
            ),
          ),
        );
      },
    );
  }
}

class _ExportHistoryButton extends StatelessWidget {
  const _ExportHistoryButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryCubit, HistoryState>(
      buildWhen: (previous, current) {
        final previousCount =
            previous is HistoryLoaded ? previous.readings.length : 0;
        final currentCount =
            current is HistoryLoaded ? current.readings.length : 0;

        return (previousCount == 0) != (currentCount == 0);
      },
      builder: (context, state) {
        if (state is! HistoryLoaded || state.isEmpty) {
          return const SizedBox.shrink();
        }

        final strings = AppLocalizations.of(context);

        return IconButton(
          tooltip: strings.exportHistory,
          icon: const Icon(Icons.copy_rounded),
          onPressed: () async {
            final content = HistoryExportBuilder.build(
              state.readings,
              strings: strings,
            );

            await Clipboard.setData(ClipboardData(text: content));

            if (!context.mounted) return;

            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(strings.copiedToClipboard),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
        );
      },
    );
  }
}
