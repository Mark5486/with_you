import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:with_you/features/settings/presentation/screen/view/settings_view.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>(
      create: (_) => getIt<SettingsCubit>(),
      child: const SettingsView(),
    );
  }
}
