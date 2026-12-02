import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

import '../cubit/onboarding_cubit.dart';
import '../cubit/onboarding_state.dart';

class StepDots extends StatelessWidget {
  const StepDots({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<OnboardingCubit, OnboardingState>(
      buildWhen: (previous, current) => previous.step != current.step,
      builder: (context, state) {
        final total = OnboardingStep.values.length;

        return Semantics(
          label: AppLocalizations.of(
            context,
          ).onboardingStepLabel(state.pageIndex + 1, total),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(total, (index) {
              final isActive = index == state.pageIndex;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 24 : 10,
                height: 10,
                decoration: BoxDecoration(
                  color:
                      isActive
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(5),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
