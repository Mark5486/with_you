import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/pasted_text/presentation/cubit/pasted_text_cubit.dart';
import 'package:with_you/features/reader/domain/usecases/save_reading_usecase.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

void setupPastedTextDependencies() {
  if (!getIt.isRegistered<PastedTextCubit>()) {
    getIt.registerFactoryParam<PastedTextCubit, AppLocalizations?, void>(
      (strings, _) => PastedTextCubit(
        getIt<SaveReadingUseCase>(),
        strings: strings ?? localizationsForCode(null),
      ),
    );
  }
}
