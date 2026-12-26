import 'dart:math';

import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';
import 'package:nfc_manager/nfc_manager.dart';

final class const Injector._() {
  static final GetIt instance = GetIt.instance;

  static void setup() => instance
    ..registerLazySingleton<LoggerRepository>(
      ConsoleLoggerRepository.pretty,
    )
    ..registerLazySingleton<NfcRepository>(
      () => NfcManagerNfcRepository(
        const NfcManager(),
        instance(),
      ),
    )
    ..registerLazySingleton<CarouselImageRepository>(
      () => BundleCarouselImageRepository(rootBundle, instance()),
    )
    ..registerFactory<CheckNfcEnabledUseCase>(
      () => CheckNfcEnabledUseCase(instance()),
    )
    ..registerFactory<LoadCarouselImagesUseCase>(
      () => LoadCarouselImagesUseCase(instance(), Random()),
    )
    ..registerFactory<OpenNfcSettingsUseCase>(
      () => OpenNfcSettingsUseCase(instance()),
    )
    ..registerFactory<StartEmulationUseCase>(
      () => StartEmulationUseCase(instance()),
    )
    ..registerFactory<WatchRemainingTimeUseCase>(
      WatchRemainingTimeUseCase.new,
    )
    ..registerFactory<CountdownCubit>(
      () => CountdownCubit(instance()),
    )
    ..registerFactory<ImagesCubit>(
      () => ImagesCubit(instance()),
    )
    ..registerFactory<NfcStatusCubit>(
      () => NfcStatusCubit(instance(), instance()),
    )
    ..registerFactory<GiftBoxCubit>(
      () => GiftBoxCubit(instance()),
    );
}
