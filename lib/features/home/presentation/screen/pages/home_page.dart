import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/home/presentation/cubit/home_cubit.dart';
import 'package:with_you/features/home/presentation/screen/view/home_screen.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return BlocProvider<HomeCubit>(
      create: (_) => getIt<HomeCubit>(param1: strings),
      child: const HomeView(),
    );
  }
}
