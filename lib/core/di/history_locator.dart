import 'package:with_you/core/di/core_locator.dart';
import 'package:with_you/features/history/presentation/cubit/history_cubit.dart';
import 'package:with_you/features/reader/domain/usecases/delete_reading_usecase.dart';
import 'package:with_you/features/reader/domain/usecases/get_readings_usecase.dart';

void setupHistoryDependencies() {
  if (!getIt.isRegistered<HistoryCubit>()) {
    getIt.registerFactory<HistoryCubit>(
      () => HistoryCubit(
        getIt<GetReadingsUseCase>(),
        getIt<DeleteReadingUseCase>(),
      ),
    );
  }
}
