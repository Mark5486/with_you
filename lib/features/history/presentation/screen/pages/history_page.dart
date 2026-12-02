import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/history/presentation/cubit/history_cubit.dart';
import 'package:with_you/features/history/presentation/screen/view/history_view.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HistoryCubit>(
      create:
          (context) =>
              getIt<HistoryCubit>(param1: AppLocalizations.of(context)),
      child: const HistoryView(),
    );
  }
}
