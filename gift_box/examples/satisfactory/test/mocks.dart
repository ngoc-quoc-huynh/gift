import 'package:bloc_test/bloc_test.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/repositories/app_info_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/gift_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/haptics_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/launcher_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';
import 'package:gift_box_satisfactory/domain/use_cases/buy_shop_item_use_case.dart';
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
import 'package:gift_box_satisfactory/ui/blocs/ada_audio/ada_audio_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/coupon_balance/coupon_balance_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape/music_tape_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items/purchased_items_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_metas/shop_item_metas_cubit.dart';
import 'package:hive_ce/hive.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:vibration_platform_interface/vibration_platform_interface.dart';

final class MockAudioPlayer() extends Mock implements AudioPlayer;

final class MockLoggerRepository() extends Mock implements LoggerRepository;

final class MockAssetRepository() extends Mock implements AssetRepository;

final class MockAudioRepository() extends Mock implements AudioRepository;

final class MockAudioPlayback() extends Mock implements AudioPlayback;

final class MockHapticsRepository() extends Mock implements HapticsRepository;

final class MockLauncherRepository() extends Mock implements LauncherRepository;

final class MockUrlLauncherPlatform()
    extends Mock
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform;

final class MockVibrationPlatform()
    extends Mock
    with MockPlatformInterfaceMixin
    implements VibrationPlatform;

final class MockNfcRepository() extends Mock implements NfcRepository;

final class MockStorage() extends Mock implements Storage;

// ignore: avoid_implementing_value_types, for mocking
final class MockPackageInfo() extends Mock implements PackageInfo;

final class MockShopRepository() extends Mock implements ShopRepository;

final class MockGiftRepository() extends Mock implements GiftRepository;

final class MockBox<T>() extends Mock implements Box<T>;

final class MockAppInfoRepository() extends Mock implements AppInfoRepository;

final class MockBuyShopItemUseCase() extends Mock implements BuyShopItemUseCase;

final class MockCheckNfcEnabledUseCase()
    extends Mock
    implements CheckNfcEnabledUseCase;

final class MockCreateAudioPlaybackUseCase()
    extends Mock
    implements CreateAudioPlaybackUseCase;

final class MockLoadAdaAudioUseCase()
    extends Mock
    implements LoadAdaAudioUseCase;

final class MockLoadAppVersionUseCase()
    extends Mock
    implements LoadAppVersionUseCase;

final class MockLoadCarouselImagesUseCase()
    extends Mock
    implements LoadCarouselImagesUseCase;

final class MockLoadMusicTapeUseCase()
    extends Mock
    implements LoadMusicTapeUseCase;

final class MockLoadPurchasedItemIdsUseCase()
    extends Mock
    implements LoadPurchasedItemIdsUseCase;

final class MockWatchShopItemMetasUseCase()
    extends Mock
    implements WatchShopItemMetasUseCase;

final class MockWatchCouponBalanceUseCase()
    extends Mock
    implements WatchCouponBalanceUseCase;

final class MockWatchPurchasedItemIdsUseCase()
    extends Mock
    implements WatchPurchasedItemIdsUseCase;

final class MockLoadShopItemUseCase()
    extends Mock
    implements LoadShopItemUseCase;

final class MockMarkGiftOpenedUseCase()
    extends Mock
    implements MarkGiftOpenedUseCase;

final class MockOpenUriUseCase() extends Mock implements OpenUriUseCase;

final class MockStartEmulationUseCase()
    extends Mock
    implements StartEmulationUseCase;

final class MockVibrateUseCase() extends Mock implements VibrateUseCase;

final class MockWatchRemainingTimeUseCase()
    extends Mock
    implements WatchRemainingTimeUseCase;

final class MockAdaAudioBloc()
    extends MockBloc<AdaAudioEvent, AdaAudioState>
    implements AdaAudioBloc;

final class MockAppVersionCubit()
    extends MockCubit<String>
    implements AppVersionCubit;

final class MockCouponBalanceCubit()
    extends MockCubit<CouponBalanceState>
    implements CouponBalanceCubit;

final class MockMusicTapeBloc()
    extends MockBloc<MusicTapeEvent, bool>
    implements MusicTapeBloc;

final class MockPurchasedItemsCubit()
    extends MockCubit<PurchasedItemsState>
    implements PurchasedItemsCubit;

final class MockSettingsCubit()
    extends MockCubit<SettingsState>
    implements SettingsCubit;

final class MockShopItemMetasCubit()
    extends MockCubit<ShopItemMetasState>
    implements ShopItemMetasCubit;
