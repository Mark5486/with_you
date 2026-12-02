import 'package:flutter/material.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/features/history/presentation/screen/pages/history_page.dart';
import 'package:with_you/features/home/presentation/screen/pages/home_page.dart';
import 'package:with_you/features/onboarding/presentation/screen/pages/onboarding_page.dart';
import 'package:with_you/features/pasted_text/presentation/screen/pages/pasted_text_page.dart';
import 'package:with_you/features/reader/presentation/screen/page/reader_page.dart';
import 'package:with_you/features/settings/presentation/screen/pages/settings_page.dart';
import 'package:with_you/features/splash/presentation/screen/pages/splash_wrapper.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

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
        final arguments = settings.arguments;
        final readingId = arguments is String ? arguments : '';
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
      case AppRoutes.pastedText:
        return MaterialPageRoute(
          builder: (_) => const PastedTextPage(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder:
              (context) => Scaffold(
                body: Center(
                  child: Text(AppLocalizations.of(context).pageNotFound),
                ),
              ),
          settings: settings,
        );
    }
  }
}
