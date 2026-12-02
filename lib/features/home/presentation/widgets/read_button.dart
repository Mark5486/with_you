import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/constants/text_style.dart';
import 'package:with_you/features/home/presentation/cubit/home_cubit.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class ReadButton extends StatelessWidget {
  const ReadButton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      label: AppLocalizations.of(context).readForMe,
      hint: AppLocalizations.of(context).readForMeHint,
      child: SizedBox(
        width: double.infinity,
        height: AppSizes.captureButtonSize + 28,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            elevation: AppSizes.elevationMedium,
            shadowColor: theme.colorScheme.primary.withValues(alpha: 0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusExtraLarge),
            ),
            textStyle: AppTextStyles.button,
          ),
          onPressed: () async {
            await Navigator.pushNamed(context, AppRoutes.reader, arguments: '');

            if (!context.mounted) return;

            await context.read<HomeCubit>().refreshLastReading();
          },
          icon: Icon(
            Icons.document_scanner_rounded,
            size: AppSizes.iconExtraLarge,
          ),
          label: Text(AppLocalizations.of(context).readForMe),
        ),
      ),
    );
  }
}
