import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/widgets/error_state_view.dart';
import 'package:with_you/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:with_you/features/splash/presentation/cubit/splash_state.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state is SplashToHome) {
          Navigator.pushReplacementNamed(context, AppRoutes.home);
        } else if (state is SplashToOnboarding) {
          Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
        }
      },
      child: BlocBuilder<SplashCubit, SplashState>(
        builder: (context, state) {
          if (state is SplashError) {
            return ErrorStateView(
              message: state.message,
              onRetry: () => context.read<SplashCubit>().decideDestination(),
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
