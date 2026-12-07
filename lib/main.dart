import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:with_you/core/constants/app_routes.dart';
import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/core/di/service_locator.dart';
import 'package:with_you/core/services/bloc_observer.dart';
import 'package:with_you/core/services/navigation_service.dart';
import 'package:with_you/core/services/routing_service.dart';
import 'package:with_you/core/theme/app_theme.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:with_you/features/settings/presentation/cubit/settings_state.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kDebugMode) {
    Bloc.observer = const AppBlocObserver();
  }

  await Hive.initFlutter();

  await initServiceLocator();

  runApp(const EyeApp());
}

class EyeApp extends StatelessWidget {
  const EyeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>.value(
      value: getIt<SettingsCubit>(),
      child: BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen:
            (previous, current) =>
                previous.displaySettings != current.displaySettings,
        builder: (context, state) {
          final display = state.displaySettings;

          final highContrast = display.highContrast;

          return MaterialApp(
            onGenerateTitle: (context) => 'With You',
            debugShowCheckedModeBanner: false,

            locale:
                display.languageCode.isEmpty
                    ? null
                    : Locale(display.languageCode),
            supportedLocales: AppLocalizations.supportedLocales,
            localeResolutionCallback:
                (deviceLocale, supported) => resolveAppLocale(deviceLocale),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],

            navigatorKey: getIt<NavigationService>().navigatorKey,
            onGenerateRoute: getIt<RoutingService>().generateRoute,

            theme: highContrast ? AppTheme.lightHighContrast : AppTheme.light,
            darkTheme: highContrast ? AppTheme.darkHighContrast : AppTheme.dark,

            builder: (context, child) {
              if (!display.largeFont || child == null) {
                return child ?? const SizedBox.shrink();
              }

              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child,
              );
            },

            initialRoute: AppRoutes.initial,
          );
        },
      ),
    );
  }
}
