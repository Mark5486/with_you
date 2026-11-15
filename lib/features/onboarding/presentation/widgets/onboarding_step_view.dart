import 'package:flutter/material.dart';

import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/constants/app_strings.dart';

import '../cubit/onboarding_state.dart';




class OnboardingStepView extends StatefulWidget {
  const OnboardingStepView({super.key, required this.step});

  final OnboardingStep step;

  @override
  State<OnboardingStepView> createState() => _OnboardingStepViewState();
}

class _OnboardingStepViewState extends State<OnboardingStepView> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.step.index);
  }

  @override
  void didUpdateWidget(OnboardingStepView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.step != widget.step && _controller.hasClients) {
      _controller.animateToPage(
        widget.step.index,
        duration: AppSizes.animNormal,
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _controller,
      physics: const NeverScrollableScrollPhysics(),

      children: const [
        _StepContent(
          icon: Icons.remove_red_eye_rounded,
          title: AppStrings.onboardingWelcomeTitle,
          message: AppStrings.onboardingWelcomeMessage,
        ),
        _StepContent(
          icon: Icons.document_scanner_rounded,
          title: AppStrings.onboardingHowToUseTitle,
          message: AppStrings.onboardingHowToUseMessage,
        ),
        _StepContent(
          icon: Icons.photo_camera_outlined,
          title: AppStrings.onboardingPermissionTitle,
          message: AppStrings.onboardingPermissionMessage,
        ),
      ],
    );
  }
}

class _StepContent extends StatelessWidget {
  const _StepContent({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;

  final String title;

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.maxContentWidth,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                label: title,
                child: Container(
                  height: 140,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: AppSizes.iconExtraLarge + 16,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.paddingExtraLarge),
              Text(
                title,
                style: theme.textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.paddingMedium),
              Text(
                message,
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
