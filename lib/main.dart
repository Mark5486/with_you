import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/constants/app_strings.dart';
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/core/services/navigation_service.dart';
import 'package:with_you/core/services/routing_service.dart';
import 'package:with_you/core/theme/app_theme.dart';
import 'package:with_you/core/utils/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  await initServiceLocator();

  runApp(const EyeApp());
}

class EyeApp extends StatelessWidget {
  const EyeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,


      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],


      navigatorKey: getIt<NavigationService>().navigatorKey,
      onGenerateRoute: getIt<RoutingService>().generateRoute,


      theme: AppTheme.light,
      darkTheme: AppTheme.dark,

      initialRoute: AppRoutes.initial,
    );
  }
}
