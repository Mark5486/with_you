import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/history/presentation/cubit/history_cubit.dart';
import 'package:with_you/features/history/presentation/screen/view/history_view.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HistoryCubit>(
      create: (_) => getIt<HistoryCubit>(),
      child: const HistoryView(),
    );
  }
}
