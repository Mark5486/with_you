import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/pasted_text/presentation/cubit/pasted_text_cubit.dart';
import 'package:with_you/features/pasted_text/presentation/screen/view/pasted_text_view.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class PastedTextPage extends StatelessWidget {
  const PastedTextPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return BlocProvider<PastedTextCubit>(
      create: (_) => getIt<PastedTextCubit>(param1: strings),
      child: const PastedTextView(),
    );
  }
}
