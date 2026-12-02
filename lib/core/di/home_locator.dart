import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/home/data/repositories/home_repository_impl.dart';
import 'package:with_you/features/home/domain/repositories/home_repository.dart';
import 'package:with_you/features/home/domain/usecases/get_last_reading_usecase.dart';
import 'package:with_you/features/home/presentation/cubit/home_cubit.dart';
import 'package:with_you/features/reader/domain/repositories/reading_repository.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

void setupHomeDependencies() {
  if (!getIt.isRegistered<HomeRepository>()) {
    getIt.registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(readingRepository: getIt<ReadingRepository>()),
    );
  }
  if (!getIt.isRegistered<GetLastReadingUseCase>()) {
    getIt.registerLazySingleton<GetLastReadingUseCase>(
      () => GetLastReadingUseCase(getIt<HomeRepository>()),
    );
  }

  if (!getIt.isRegistered<HomeCubit>()) {
    getIt.registerFactoryParam<HomeCubit, AppLocalizations?, void>(
      (strings, _) => HomeCubit(
        getIt<GetLastReadingUseCase>(),
        strings: strings ?? localizationsForCode(null),
      ),
    );
  }
}
