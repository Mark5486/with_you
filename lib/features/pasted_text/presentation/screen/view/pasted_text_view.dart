import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/features/pasted_text/presentation/cubit/pasted_text_cubit.dart';
import 'package:with_you/features/pasted_text/presentation/cubit/pasted_text_state.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class PastedTextView extends StatelessWidget {
  const PastedTextView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return BlocConsumer<PastedTextCubit, PastedTextState>(
      listenWhen:
          (previous, current) =>
              current is PastedTextSaved || current is PastedTextError,
      listener: (context, state) async {
        if (state is PastedTextSaved) {
          await Navigator.pushReplacementNamed(
            context,
            AppRoutes.reader,
            arguments: state.readingId,
          );
          return;
        }

        if (state is PastedTextError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                behavior: SnackBarBehavior.floating,
              ),
            );
        }
      },
      builder: (context, state) {
        final editing = state is PastedTextEditing ? state : null;
        final isSaving = state is PastedTextSaving;

        return Scaffold(
          appBar: AppBar(title: Text(strings.pastedTextTitle)),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.paddingLarge),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        enabled: !isSaving,
                        minLines: 8,
                        maxLines: 14,
                        autofocus: true,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: strings.pastedTextHint,
                          errorText: editing?.validationError,
                        ),
                        onChanged:
                            (value) => context
                                .read<PastedTextCubit>()
                                .updateText(value),
                      ),
                      const SizedBox(height: AppSizes.paddingLarge),
                      SizedBox(
                        height: AppSizes.buttonHeight,
                        child: ElevatedButton.icon(
                          onPressed:
                              isSaving
                                  ? null
                                  : () =>
                                      context.read<PastedTextCubit>().submit(
                                        emptyErrorMessage:
                                            strings.pastedTextEmpty,
                                      ),
                          icon:
                              isSaving
                                  ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : const Icon(Icons.volume_up_rounded),
                          label: Text(strings.startReading),
                        ),
                      ),
                    ],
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
