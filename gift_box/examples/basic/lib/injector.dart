import 'package:get_it/get_it.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_basic/domain/use_cases/start_emulation_use_case.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';
import 'package:logger/logger.dart';
import 'package:nfc_manager/nfc_manager.dart';

final class const Injector._() {
  static final GetIt instance = GetIt.instance;

  static void setup() => instance
    ..registerLazySingleton<LoggerRepository>(
      () => ConsoleLoggerRepository(Logger()),
    )
    ..registerLazySingleton<NfcRepository>(
      () => NfcManagerNfcRepository(
        const NfcManager(),
        instance(),
      ),
    )
    ..registerFactory<StartEmulationUseCase>(
      () => StartEmulationUseCase(instance()),
    )
    ..registerFactory<GiftBoxCubit>(
      () => GiftBoxCubit(instance()),
    );
}
