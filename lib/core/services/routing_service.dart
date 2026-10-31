import 'package:flutter/material.dart';
import 'package:with_you/core/routes/app_router.dart';

abstract interface class RoutingService {
  Route<dynamic> generateRoute(RouteSettings settings);
}

class RoutingServiceImpl implements RoutingService {
  @override
  Route<dynamic> generateRoute(RouteSettings settings) {
    return AppRouter.generateRoute(settings);
  }
}
