import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/local_storage_keys.dart';
import '../services/camera_service.dart';
import '../services/image_cleaner.dart';
import '../services/image_cleaner_io.dart'
    if (dart.library.js_interop) '../services/image_cleaner_web.dart';
import '../services/image_picker_service.dart';
import '../services/local_storage_service.dart';
import '../services/navigation_service.dart';
import '../services/routing_service.dart';
import '../services/text_recognition_service.dart';
import '../services/text_recognition_service_mobile.dart'
    if (dart.library.js_interop) '../services/text_recognition_service_web.dart';
import '../services/text_to_speech_service.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupCoreLocator() async {
  final preferences = await SharedPreferences.getInstance();
  if (!getIt.isRegistered<SharedPreferences>()) {
    getIt.registerSingleton<SharedPreferences>(preferences);
  }

  if (!getIt.isRegistered<LocalStorageService>()) {
    getIt.registerLazySingleton<LocalStorageService>(
      () => LocalStorageServiceImpl(getIt<SharedPreferences>()),
    );
  }

  if (!getIt.isRegistered<NavigationService>()) {
    getIt.registerLazySingleton<NavigationService>(
      () => NavigationServiceImpl(),
    );
  }

  if (!getIt.isRegistered<RoutingService>()) {
    getIt.registerLazySingleton<RoutingService>(() => RoutingServiceImpl());
  }

  if (!getIt.isRegistered<CameraService>()) {
    getIt.registerLazySingleton<CameraService>(() => CameraServiceImpl());
  }

  if (!getIt.isRegistered<ImagePickerService>()) {
    getIt.registerLazySingleton<ImagePickerService>(
      () => ImagePickerServiceImpl(),
    );
  }

  if (!getIt.isRegistered<TextRecognitionService>()) {
    getIt.registerLazySingleton<TextRecognitionService>(
      () => TextRecognitionServiceImpl(),
    );
  }

  if (!getIt.isRegistered<ImageCleaner>()) {
    getIt.registerLazySingleton<ImageCleaner>(() => ImageCleanerImpl());
  }

  if (!getIt.isRegistered<TextToSpeechService>()) {
    getIt.registerLazySingleton<TextToSpeechService>(
      () => TextToSpeechServiceImpl(
        initialRate: preferences.getDouble(LocalStorageKeys.speechRate) ?? 1.0,
        initialPitch:
            preferences.getDouble(LocalStorageKeys.speechPitch) ?? 1.0,
      ),
    );
  }
}
