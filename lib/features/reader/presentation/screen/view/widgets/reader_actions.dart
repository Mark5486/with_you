part of '../reader_view.dart';

class _NewReadingButton extends StatelessWidget {
  const _NewReadingButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderCubit, ReaderState>(
      buildWhen:
          (previous, current) =>
              previous is ReaderSuccess != (current is ReaderSuccess),
      builder: (context, state) {
        final hasReading = state is ReaderSuccess;

        if (!hasReading) return const SizedBox.shrink();

        return IconButton(
          tooltip: AppLocalizations.of(context).newReading,
          onPressed: () => context.read<ReaderCubit>().startNewReading(),
          icon: const Icon(Icons.photo_camera_outlined),
        );
      },
    );
  }
}

class _SaveReadingButton extends StatelessWidget {
  const _SaveReadingButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderCubit, ReaderState>(
      buildWhen: (previous, current) {
        if (previous is ReaderSuccess != (current is ReaderSuccess)) {
          return true;
        }

        final wasSaving = previous is ReaderSuccess ? previous.isSaving : false;
        final isSaving = current is ReaderSuccess ? current.isSaving : false;

        return wasSaving != isSaving;
      },
      builder: (context, state) {
        if (state is! ReaderSuccess) return const SizedBox.shrink();

        final isSaving = state.isSaving;

        return IconButton(
          tooltip: AppLocalizations.of(context).saveReading,
          onPressed:
              isSaving
                  ? null
                  : () => context.read<ReaderCubit>().saveToHistory(),
          icon:
              isSaving
                  ? const InlineSpinner()
                  : const Icon(Icons.bookmark_add_outlined),
        );
      },
    );
  }
}

abstract class _ReaderSuccessAction extends StatelessWidget {
  const _ReaderSuccessAction();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderCubit, ReaderState>(
      buildWhen:
          (previous, current) =>
              previous is ReaderSuccess != (current is ReaderSuccess),
      builder: (context, state) {
        if (state is! ReaderSuccess) return const SizedBox.shrink();

        return buildForReading(context, state);
      },
    );
  }

  Widget buildForReading(BuildContext context, ReaderSuccess state);
}

void _showFloatingSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
}

class _CopyTextButton extends _ReaderSuccessAction {
  const _CopyTextButton();

  @override
  Widget buildForReading(BuildContext context, ReaderSuccess state) {
    final strings = AppLocalizations.of(context);

    return IconButton(
      tooltip: strings.copyText,
      icon: const Icon(Icons.copy_rounded),
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: state.reading.text));

        if (!context.mounted) return;

        _showFloatingSnackBar(context, strings.copiedToClipboard);
      },
    );
  }
}

class _EditTextButton extends _ReaderSuccessAction {
  const _EditTextButton();

  @override
  Widget buildForReading(BuildContext context, ReaderSuccess state) {
    return IconButton(
      tooltip: AppLocalizations.of(context).editText,
      icon: const Icon(Icons.edit_note_rounded),
      onPressed: () => _showEditSheet(context, state),
    );
  }

  Future<void> _showEditSheet(BuildContext context, ReaderSuccess state) async {
    final strings = AppLocalizations.of(context);
    final cubit = context.read<ReaderCubit>();

    final controller = TextEditingController(text: state.reading.text);

    final direction = ReadingLanguageDetector.resolveDirection(
      state.reading.language,
      fallback: Directionality.of(context),
    );

    final newText = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            right: AppSizes.paddingLarge,
            left: AppSizes.paddingLarge,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.editTextTitle,
                style: Theme.of(sheetContext).textTheme.displaySmall,
              ),
              const SizedBox(height: AppSizes.paddingSmall),
              Text(
                strings.editTextHint,
                style: Theme.of(sheetContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSizes.paddingMedium),
              TextField(
                controller: controller,
                minLines: 5,
                maxLines: 10,
                autofocus: true,
                textDirection: direction,
              ),
              const SizedBox(height: AppSizes.paddingMedium),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: Text(strings.cancel),
                  ),
                  const SizedBox(width: AppSizes.paddingSmall),
                  ElevatedButton(
                    onPressed:
                        () => Navigator.pop(sheetContext, controller.text),
                    child: Text(strings.saveAndRead),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingLarge),
            ],
          ),
        );
      },
    );

    controller.dispose();

    if (newText == null) return;

    await cubit.updateReadingText(newText);
  }
}
