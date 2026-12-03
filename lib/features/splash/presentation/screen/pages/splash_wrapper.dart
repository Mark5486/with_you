import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:with_you/features/splash/presentation/screen/view/splash_view.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class SplashWrapper extends StatelessWidget {
  const SplashWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return BlocProvider<SplashCubit>(
      create: (_) => getIt<SplashCubit>(param1: strings),
      child: const SplashView(),
    );
  }
}
