import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/history/presentation/cubit/history_cubit.dart';
import 'package:with_you/features/reader/domain/usecases/delete_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_readings_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/toggle_pin_usecase.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

void setupHistoryDependencies() {
  if (!getIt.isRegistered<HistoryCubit>()) {
    getIt.registerFactoryParam<HistoryCubit, AppLocalizations?, void>(
      (strings, _) => HistoryCubit(
        getIt<GetReadingsUseCase>(),
        getIt<DeleteReadingUseCase>(),
        togglePinUseCase: getIt<TogglePinUseCase>(),
        restoreReadingUseCase: getIt<SaveReadingUseCase>(),
        strings: strings ?? localizationsForCode(null),
      ),
    );
  }
}
