import 'dart:math';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/repositories/app_info_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/gift_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/haptics_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/launcher_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';
import 'package:gift_box_satisfactory/domain/use_cases/buy_shop_item_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/check_gift_opened_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/check_nfc_enabled_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/create_audio_playback_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_ada_audio_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_app_version_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_carousel_images_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_music_tape_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_purchased_item_ids_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_shop_item_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/mark_gift_opened_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/open_uri_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/start_emulation_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/vibrate_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_coupon_balance_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_purchased_item_ids_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_remaining_time_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_shop_item_metas_use_case.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/bundle_asset_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/hive_shop_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/hydrated_storage_gift_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/just_audio_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/package_info_app_info_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/url_launcher_repository.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/vibration_haptics_repository.dart';
import 'package:gift_box_satisfactory/ui/blocs/ada_audio/ada_audio_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/countdown/countdown_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/coupon_balance/coupon_balance_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/gift_box/gift_box_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/images/images_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape/music_tape_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items/purchased_items_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item/shop_item_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_metas/shop_item_metas_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_purchase/shop_item_purchase_cubit.dart';
import 'package:hive_ce/hive.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:logger/logger.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

final class const Injector._() {
  static final GetIt instance = GetIt.instance;

  /// Registers the logger first, so startup errors can be logged.
  static void setupLogger() => instance.registerLazySingleton<LoggerRepository>(
    () => ConsoleLoggerRepository(
      Logger(
        printer: PrettyPrinter(
          methodCount: 4,
          excludePaths: [
            'package:gift_box/src/infrastructure/repositories/console_logger_repository.dart',
          ],
        ),
      ),
    ),
  );

  static Future<void> setupDependencies() async {
    final hiveBox = await _initHive();

    instance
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
      ..registerLazySingleton<GiftRepository>(
        () => HydratedStorageGiftRepository(
          HydratedBloc.storage,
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
        () => NfcManagerNfcRepository(
          const NfcManager(),
          instance<LoggerRepository>(),
        ),
      )
      ..registerLazySingleton<ShopRepository>(
        () => HiveShopRepository(hiveBox, instance<LoggerRepository>()),
      )
      ..registerLazySingleton<Random>(Random.new);
    _registerUseCases();
    _registerBlocs();
    await instance.allReady();
  }

  static void _registerUseCases() => instance
    ..registerFactory<BuyShopItemUseCase>(
      () => BuyShopItemUseCase(instance<ShopRepository>()),
    )
    ..registerFactory<CheckGiftOpenedUseCase>(
      () => CheckGiftOpenedUseCase(instance<GiftRepository>()),
    )
    ..registerFactory<CheckNfcEnabledUseCase>(
      () => CheckNfcEnabledUseCase(instance<NfcRepository>()),
    )
    ..registerFactory<CreateAudioPlaybackUseCase>(
      () => CreateAudioPlaybackUseCase(instance<AudioRepository>()),
    )
    ..registerFactory<LoadAdaAudioUseCase>(
      () => LoadAdaAudioUseCase(instance<ShopRepository>()),
    )
    ..registerFactory<LoadAppVersionUseCase>(
      () => LoadAppVersionUseCase(instance<AppInfoRepository>()),
    )
    ..registerFactory<LoadCarouselImagesUseCase>(
      () => LoadCarouselImagesUseCase(
        instance<AssetRepository>(),
        instance<Random>(),
      ),
    )
    ..registerFactory<LoadMusicTapeUseCase>(
      () =>
          LoadMusicTapeUseCase(instance<AssetRepository>(), instance<Random>()),
    )
    ..registerFactory<LoadPurchasedItemIdsUseCase>(
      () => LoadPurchasedItemIdsUseCase(instance<ShopRepository>()),
    )
    ..registerFactory<WatchCouponBalanceUseCase>(
      () => WatchCouponBalanceUseCase(instance<ShopRepository>()),
    )
    ..registerFactory<WatchPurchasedItemIdsUseCase>(
      () => WatchPurchasedItemIdsUseCase(instance<ShopRepository>()),
    )
    ..registerFactory<WatchShopItemMetasUseCase>(
      () => WatchShopItemMetasUseCase(instance<ShopRepository>()),
    )
    ..registerFactory<LoadShopItemUseCase>(
      () => LoadShopItemUseCase(instance<ShopRepository>()),
    )
    ..registerFactory<MarkGiftOpenedUseCase>(
      () => MarkGiftOpenedUseCase(instance<GiftRepository>()),
    )
    ..registerFactory<OpenUriUseCase>(
      () => OpenUriUseCase(instance<LauncherRepository>()),
    )
    ..registerFactory<StartEmulationUseCase>(
      () => StartEmulationUseCase(instance<NfcRepository>()),
    )
    ..registerFactory<VibrateUseCase>(
      () => VibrateUseCase(instance<HapticsRepository>()),
    )
    ..registerFactory<WatchRemainingTimeUseCase>(
      () => WatchRemainingTimeUseCase(clock),
    );

  static void _registerBlocs() => instance
    ..registerFactory<AdaAudioBloc>(
      () => AdaAudioBloc(
        instance<LoadAdaAudioUseCase>(),
        instance<LoadPurchasedItemIdsUseCase>(),
        instance<CreateAudioPlaybackUseCase>(),
      ),
    )
    ..registerFactory<AppVersionCubit>(
      () => AppVersionCubit(instance<LoadAppVersionUseCase>()),
    )
    ..registerFactory<CountdownCubit>(
      () => CountdownCubit(instance<WatchRemainingTimeUseCase>()),
    )
    ..registerFactory<CouponBalanceCubit>(
      () => CouponBalanceCubit(instance<WatchCouponBalanceUseCase>()),
    )
    ..registerFactory<GiftBoxBloc>(
      () => GiftBoxBloc(
        instance<StartEmulationUseCase>(),
        instance<VibrateUseCase>(),
        instance<MarkGiftOpenedUseCase>(),
      ),
    )
    ..registerFactory<ImagesCubit>(
      () => ImagesCubit(instance<LoadCarouselImagesUseCase>()),
    )
    ..registerFactory<MusicTapeBloc>(
      () => MusicTapeBloc(
        instance<LoadMusicTapeUseCase>(),
        instance<CreateAudioPlaybackUseCase>(),
      ),
    )
    ..registerFactory<NfcStatusCubit>(
      () => NfcStatusCubit(instance<CheckNfcEnabledUseCase>()),
    )
    ..registerFactory<PurchasedItemsCubit>(
      () => PurchasedItemsCubit(instance<WatchPurchasedItemIdsUseCase>()),
    )
    ..registerFactory<SettingsCubit>(
      () => SettingsCubit(instance<OpenUriUseCase>()),
    )
    ..registerFactory<ShopItemCubit>(
      () => ShopItemCubit(instance<LoadShopItemUseCase>()),
    )
    ..registerFactory<ShopItemMetasCubit>(
      () => ShopItemMetasCubit(instance<WatchShopItemMetasUseCase>()),
    )
    ..registerFactory<ShopItemPurchaseCubit>(
      () => ShopItemPurchaseCubit(instance<BuyShopItemUseCase>()),
    );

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
