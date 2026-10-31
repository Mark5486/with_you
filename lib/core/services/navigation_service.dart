import 'package:flutter/material.dart';

abstract interface class NavigationService {
  GlobalKey<NavigatorState> get navigatorKey;

  Future<void> pushNamed(String routeName, {Object? arguments});

  Future<void> pushReplacementNamed(String routeName, {Object? arguments});

  Future<void> pushNamedAndRemoveUntil(
    String routeName, {
    Object? arguments,
    String? untilRouteName,
  });

  void pop<T extends Object?>([T? result]);

  Future<bool> maybePop<T extends Object?>([T? result]);

  void popUntil(String routeName);

  bool canPop();
}

class NavigationServiceImpl implements NavigationService {
  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  NavigatorState get _navigator {
    final navigator = navigatorKey.currentState;

    if (navigator == null) {
      throw StateError('Navigator state is not available');
    }

    return navigator;
  }

  @override
  Future<void> pushNamed(String routeName, {Object? arguments}) async {
    await _navigator.pushNamed(routeName, arguments: arguments);
  }

  @override
  Future<void> pushReplacementNamed(
    String routeName, {
    Object? arguments,
  }) async {
    await _navigator.pushReplacementNamed(routeName, arguments: arguments);
  }

  @override
  Future<void> pushNamedAndRemoveUntil(
    String routeName, {
    Object? arguments,
    String? untilRouteName,
  }) async {
    await _navigator.pushNamedAndRemoveUntil(
      routeName,
      untilRouteName == null
          ? (_) => false
          : (route) => route.settings.name == untilRouteName,
      arguments: arguments,
    );
  }

  @override
  void pop<T extends Object?>([T? result]) {
    _navigator.pop<T>(result);
  }

  @override
  Future<bool> maybePop<T extends Object?>([T? result]) {
    return _navigator.maybePop<T>(result);
  }

  @override
  void popUntil(String routeName) {
    _navigator.popUntil((route) => route.settings.name == routeName);
  }

  @override
  bool canPop() {
    return _navigator.canPop();
  }
}
