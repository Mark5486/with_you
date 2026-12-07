import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/core/di/history_locator.dart';
import 'package:with_you/core/di/home_locator.dart';
import 'package:with_you/core/di/onboarding_locator.dart';
import 'package:with_you/core/di/pasted_text_locator.dart';
import 'package:with_you/core/di/reader_locator.dart';
import 'package:with_you/core/di/settings_locator.dart';
import 'package:with_you/core/di/splash_locator.dart';

Future<void> initServiceLocator() async {
  await setupCoreLocator();

  setupSplashDependencies();
  setupOnboardingDependencies();
  setupHomeDependencies();
  setupHistoryDependencies();
  setupSettingsDependencies();
  setupReaderDependencies();
  setupPastedTextDependencies();
}
