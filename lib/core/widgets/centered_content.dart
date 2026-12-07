import 'package:flutter/material.dart';
import 'package:with_you/core/constants/app_sizes.dart';

class CenteredContent extends StatelessWidget {
  const CenteredContent({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: child,
        ),
      ),
    );
  }
}
