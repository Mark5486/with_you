import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:with_you/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:with_you/features/onboarding/presentation/widgets/onboarding_step_view.dart';
import 'package:with_you/features/onboarding/presentation/widgets/step_dots.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen:
          (previous, current) =>
              (!previous.isFinished && current.isFinished) ||
              (current.error != null && current.error != previous.error),
      listener: (context, state) {
        if (state.isFinished) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.home,
            (route) => false,
          );
          return;
        }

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
      },
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<OnboardingCubit, OnboardingState>(
            builder: (context, state) {
              return Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingSmall,
                    ),
                    child: _TopRow(),
                  ),
                  Expanded(child: OnboardingStepView(step: state.step)),
                  const SizedBox(height: AppSizes.paddingLarge),
                  const StepDots(),
                  const SizedBox(height: AppSizes.paddingLarge),
                  const _BottomButton(),
                  const SizedBox(height: AppSizes.paddingMedium),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopRow extends StatelessWidget {
  const _TopRow();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      buildWhen:
          (previous, current) =>
              previous.isFinishing != current.isFinishing ||
              previous.isSpeaking != current.isSpeaking,
      builder: (context, state) {
        final busy = state.isFinishing;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: AppLocalizations.of(context).onboardingReplay,
              onPressed:
                  busy
                      ? null
                      : () =>
                          context.read<OnboardingCubit>().replayCurrentStep(),
              icon: const Icon(Icons.volume_up_rounded),
            ),
            TextButton(
              onPressed:
                  busy ? null : () => context.read<OnboardingCubit>().skipAll(),
              child: Text(AppLocalizations.of(context).onboardingSkip),
            ),
          ],
        );
      },
    );
  }
}

class _BottomButton extends StatelessWidget {
  const _BottomButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      buildWhen:
          (previous, current) =>
              previous.step != current.step ||
              previous.isFinishing != current.isFinishing,
      builder: (context, state) {
        final isLast = state.isLastStep;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingLarge,
              ),
              child: SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight,
                child: ElevatedButton.icon(
                  onPressed:
                      state.isFinishing
                          ? null
                          : () =>
                              isLast
                                  ? context
                                      .read<OnboardingCubit>()
                                      .finishOnboarding()
                                  : context.read<OnboardingCubit>().nextStep(),
                  icon:
                      state.isFinishing
                          ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : Icon(
                            isLast
                                ? Icons.rocket_launch_rounded
                                : Icons.arrow_forward_rounded,
                          ),
                  label: Text(
                    isLast
                        ? AppLocalizations.of(context).onboardingStart
                        : AppLocalizations.of(context).onboardingNext,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
