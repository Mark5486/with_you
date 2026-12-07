import 'package:flutter/material.dart';
import 'package:with_you/core/constants/app_sizes.dart';

class InlineSpinner extends StatelessWidget {
  const InlineSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: AppSizes.iconMedium,
      width: AppSizes.iconMedium,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
}
