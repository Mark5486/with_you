import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/routes/app_router.dart';

void main() {
  test('the reader route accepts a string reading id', () {
    final route = AppRouter.generateRoute(
      const RouteSettings(name: AppRoutes.reader, arguments: 'reading-1'),
    );

    expect(route, isA<MaterialPageRoute<dynamic>>());
  });

  test('the reader route tolerates a non-string argument', () {
    final route = AppRouter.generateRoute(
      const RouteSettings(name: AppRoutes.reader, arguments: 42),
    );

    expect(route, isA<MaterialPageRoute<dynamic>>());
  });

  test('every declared route resolves', () {
    for (final name in [
      AppRoutes.initial,
      AppRoutes.home,
      AppRoutes.onboarding,
      AppRoutes.history,
      AppRoutes.settings,
      AppRoutes.pastedText,
    ]) {
      expect(
        AppRouter.generateRoute(RouteSettings(name: name)),
        isA<Route<dynamic>>(),
      );
    }
  });

  test('an unknown route still resolves to a page', () {
    expect(
      AppRouter.generateRoute(const RouteSettings(name: '/missing')),
      isA<Route<dynamic>>(),
    );
  });
}
