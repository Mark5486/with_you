import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/core/services/camera_service.dart';
import 'package:with_you/core/services/image_cleaner.dart';
import 'package:with_you/core/services/image_picker_service.dart';
import 'package:with_you/core/services/text_recognition_service.dart';
import 'package:with_you/core/services/text_to_speech_service.dart';
import 'package:with_you/features/reader/data/datasources/reading_local_data_source.dart';
import 'package:with_you/features/reader/data/datasources/reading_local_data_source_mobile.dart'
    if (dart.library.js_interop) 'package:with_you/features/reader/data/datasources/reading_local_data_source_web.dart';
import 'package:with_you/features/reader/data/repositories/capture_repository_impl.dart';
import 'package:with_you/features/reader/data/repositories/reading_repository_impl.dart';
import 'package:with_you/features/reader/domain/repositories/capture_repository.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';
import 'package:with_you/features/reader/domain/usecases/capture_and_recognize_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/delete_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_readings_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/pick_and_recognize_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/start_camera_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/stop_camera_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/toggle_pin_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/toggle_torch_usecase.dart';
import 'package:with_you/features/reader/presentation/cubit/reader_cubit.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

void setupReaderDependencies() {
  if (!getIt.isRegistered<ReadingLocalDataSource>()) {
    getIt.registerLazySingleton<ReadingLocalDataSource>(
      () => ReadingLocalDataSourceImpl(),
    );
  }

  if (!getIt.isRegistered<CaptureRepository>()) {
    getIt.registerLazySingleton<CaptureRepository>(
      () => CaptureRepositoryImpl(
        cameraService: getIt<CameraService>(),
        recognitionService: getIt<TextRecognitionService>(),
        imageCleaner: getIt<ImageCleaner>(),
        imagePicker: getIt<ImagePickerService>(),
      ),
    );
  }

  if (!getIt.isRegistered<ReadingRepository>()) {
    getIt.registerLazySingleton<ReadingRepository>(
      () => ReadingRepositoryImpl(
        localDataSource: getIt<ReadingLocalDataSource>(),
      ),
    );
  }

  if (!getIt.isRegistered<StartCameraUseCase>()) {
    getIt.registerLazySingleton<StartCameraUseCase>(
      () => StartCameraUseCase(getIt<CaptureRepository>()),
    );
  }

  if (!getIt.isRegistered<StopCameraUseCase>()) {
    getIt.registerLazySingleton<StopCameraUseCase>(
      () => StopCameraUseCase(getIt<CaptureRepository>()),
    );
  }

  if (!getIt.isRegistered<ToggleTorchUseCase>()) {
    getIt.registerLazySingleton<ToggleTorchUseCase>(
      () => ToggleTorchUseCase(getIt<CaptureRepository>()),
    );
  }

  if (!getIt.isRegistered<CaptureAndRecognizeUseCase>()) {
    getIt.registerLazySingleton<CaptureAndRecognizeUseCase>(
      () => CaptureAndRecognizeUseCase(getIt<CaptureRepository>()),
    );
  }

  if (!getIt.isRegistered<PickAndRecognizeUseCase>()) {
    getIt.registerLazySingleton<PickAndRecognizeUseCase>(
      () => PickAndRecognizeUseCase(getIt<CaptureRepository>()),
    );
  }

  if (!getIt.isRegistered<GetReadingUseCase>()) {
    getIt.registerLazySingleton<GetReadingUseCase>(
      () => GetReadingUseCase(getIt<ReadingRepository>()),
    );
  }

  if (!getIt.isRegistered<GetReadingsUseCase>()) {
    getIt.registerLazySingleton<GetReadingsUseCase>(
      () => GetReadingsUseCase(getIt<ReadingRepository>()),
    );
  }

  if (!getIt.isRegistered<SaveReadingUseCase>()) {
    getIt.registerLazySingleton<SaveReadingUseCase>(
      () => SaveReadingUseCase(getIt<ReadingRepository>()),
    );
  }

  if (!getIt.isRegistered<DeleteReadingUseCase>()) {
    getIt.registerLazySingleton<DeleteReadingUseCase>(
      () => DeleteReadingUseCase(getIt<ReadingRepository>()),
    );
  }

  if (!getIt.isRegistered<TogglePinUseCase>()) {
    getIt.registerLazySingleton<TogglePinUseCase>(
      () => TogglePinUseCase(getIt<ReadingRepository>()),
    );
  }

  if (!getIt.isRegistered<ReaderCubit>()) {
    getIt.registerFactoryParam<ReaderCubit, String, AppLocalizations?>(
      (readingId, strings) => ReaderCubit(
        getIt<StartCameraUseCase>(),
        getIt<StopCameraUseCase>(),
        getIt<ToggleTorchUseCase>(),
        getIt<CaptureAndRecognizeUseCase>(),
        getIt<GetReadingUseCase>(),
        getIt<SaveReadingUseCase>(),
        pickAndRecognizeUseCase: getIt<PickAndRecognizeUseCase>(),
        readingId: readingId,
        ttsService: getIt<TextToSpeechService>(),
        strings: strings ?? localizationsForCode(null),
      ),
    );
  }
}
