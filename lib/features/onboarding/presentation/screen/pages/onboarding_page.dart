import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:with_you/features/onboarding/presentation/screen/view/onboarding_view.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OnboardingCubit>(
      create:
          (context) =>
              getIt<OnboardingCubit>(param1: AppLocalizations.of(context)),
      child: const OnboardingView(),
    );
  }
}
