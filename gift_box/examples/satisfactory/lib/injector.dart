import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/repositories/app_info_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/haptics_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/launcher_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/bundle_asset_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/hive_shop_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/just_audio_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/package_info_app_info_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/url_launcher_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/vibration_haptics_repository.dart';
import 'package:hive_ce/hive.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:logger/logger.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

final class Injector {
  const Injector._();

  static final GetIt instance = GetIt.instance;

  static Future<void> setupDependencies() async {
    final hiveBox = await _initHive();

    instance
      ..registerLazySingleton<LoggerRepository>(
        () => ConsoleLoggerRepository(
          Logger(
            printer: PrettyPrinter(stackTraceBeginIndex: 2, methodCount: 4),
          ),
        ),
      )
      ..registerSingletonAsync<AppInfoRepository>(
        () async =>
            PackageInfoAppInfoRepository(await PackageInfo.fromPlatform()),
      )
      ..registerLazySingleton<AssetRepository>(
        () => BundleAssetRepository(rootBundle),
      )
      ..registerLazySingleton<AudioRepository>(
        () => JustAudioRepository(
          AudioPlayer.new,
          instance<LoggerRepository>(),
        ),
      )
      ..registerLazySingleton<HapticsRepository>(
        () => VibrationHapticsRepository(instance<LoggerRepository>()),
      )
      ..registerLazySingleton<LauncherRepository>(
        () => UrlLauncherRepository(instance<LoggerRepository>()),
      )
      ..registerLazySingleton<NfcRepository>(
        () => const NfcManagerNfcRepository(NfcManager()),
      )
      ..registerLazySingleton<ShopRepository>(
        () => HiveShopRepository(hiveBox, instance<LoggerRepository>()),
      )
      ..registerLazySingleton<Random>(Random.new)
      ..registerFactoryParam<Timer, Duration, void Function(Timer timer)>(
        Timer.periodic,
      );
  }

  static Future<Box<bool>> _initHive() async {
    final appDir = await getApplicationDocumentsDirectory();
    Hive.init(appDir.path);

    final [
      hiveBox as Box<bool>,
      hiveStorage as HydratedStorage,
    ] = await Future.wait(
      [
        Hive.openBox<bool>('shop_items'),
        HydratedStorage.build(
          storageDirectory: HydratedStorageDirectory(appDir.path),
        ),
      ],
    );
    HydratedBloc.storage = hiveStorage;

    return hiveBox;
  }
}
