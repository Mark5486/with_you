import 'package:flutter/material.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/constants/app_strings.dart';
import 'package:with_you/features/history/presentation/screen/pages/history_page.dart';
import 'package:with_you/features/home/presentation/screen/pages/home_page.dart';
import 'package:with_you/features/onboarding/presentation/screen/pages/onboarding_page.dart';
import 'package:with_you/features/reader/presentation/screen/page/reader_page.dart';
import 'package:with_you/features/settings/presentation/screen/pages/settings_page.dart';
import 'package:with_you/features/splash/presentation/screen/pages/splash_wrapper.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.initial:
        return MaterialPageRoute(
          builder: (_) => const SplashWrapper(),
          settings: settings,
        );

      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const HomePage(),
          settings: settings,
        );

      case AppRoutes.reader:
        final readingId = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => ReaderPage(readingId: readingId),
          settings: settings,
        );
      case AppRoutes.onboarding:
        return MaterialPageRoute(
          builder: (_) => const OnboardingPage(),
          settings: settings,
        );
      case AppRoutes.history:
        return MaterialPageRoute(
          builder: (_) => const HistoryPage(),
          settings: settings,
        );
      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsPage(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder:
              (_) => const Scaffold(
                body: Center(child: Text(AppStrings.pageNotFound)),
              ),
          settings: settings,
        );
    }
  }
}
