import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:with_you/core/constants/app_sizes.dart';
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/core/services/camera_service.dart';
import 'package:with_you/core/utils/reading_language_detector.dart';
import 'package:with_you/core/widgets/centered_content.dart';
import 'package:with_you/core/widgets/error_state_view.dart';
import 'package:with_you/core/widgets/inline_spinner.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_cubit.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_state.dart';
import 'package:with_you/features/reader/presentation/widgets/reading_text_card.dart';
import 'package:with_you/features/reader/presentation/widgets/speech_controls_bar.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

part 'widgets/reader_views.dart';
part 'widgets/scan_overlay.dart';
part 'widgets/reader_controls.dart';
part 'widgets/reader_actions.dart';

class ReaderView extends StatefulWidget {
  const ReaderView({super.key});

  @override
  State<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (!mounted) return;

    switch (lifecycleState) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        context.read<ReaderCubit>().handleAppBackground();
      case AppLifecycleState.resumed:
        context.read<ReaderCubit>().handleAppResume();
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReaderCubit, ReaderState>(
      listenWhen: _shouldShowError,
      listener: _showError,
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: const SafeArea(child: _ReaderBody()),
      ),
    );
  }

  bool _shouldShowError(ReaderState previous, ReaderState current) {
    if (current is ReaderError) return true;

    if (current is! ReaderSuccess) return false;

    final previousSuccess = previous is ReaderSuccess ? previous : null;

    final saveErrorChanged =
        current.saveError != null &&
        current.saveError != previousSuccess?.saveError;

    final speakErrorChanged =
        current.speakError != null &&
        current.speakError != previousSuccess?.speakError;

    return saveErrorChanged || speakErrorChanged;
  }

  void _showError(BuildContext context, ReaderState state) {
    String? message;

    if (state is ReaderError) {
      message = state.message;
    } else if (state is ReaderSuccess) {
      message = state.saveError ?? state.speakError;
    }

    if (message == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(AppLocalizations.of(context).reader),
      actions: const [
        _EditTextButton(),
        _CopyTextButton(),
        _NewReadingButton(),
        _SaveReadingButton(),
      ],
    );
  }
}
