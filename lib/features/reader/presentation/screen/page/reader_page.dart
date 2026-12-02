import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_cubit.dart';
import 'package:with_you/features/reader/presentation/screen/view/reader_view.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

class ReaderPage extends StatelessWidget {
  const ReaderPage({super.key, required this.readingId});

  final String readingId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReaderCubit>(
      create:
          (context) => getIt<ReaderCubit>(
            param1: readingId,
            param2: AppLocalizations.of(context),
          ),
      child: const ReaderView(),
    );
  }
}
