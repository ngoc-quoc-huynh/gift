import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/repositories/app_info_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/asset_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/audio_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/haptics_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/launcher_repository.dart';
import 'package:gift_box_satisfactory/domain/repositories/shop_repository.dart';
import 'package:hive_ce/hive.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';

final class MockAudioPlayer extends Mock implements AudioPlayer {}

final class MockLogger extends Mock implements Logger {}

final class MockLoggerRepository extends Mock implements LoggerRepository {}

final class MockAssetRepository extends Mock implements AssetRepository {}

final class MockAudioRepository extends Mock implements AudioRepository {}

final class MockAudioPlayback extends Mock implements AudioPlayback {}

final class MockHapticsRepository extends Mock implements HapticsRepository {}

final class MockLauncherRepository extends Mock implements LauncherRepository {}

final class MockNfcRepository extends Mock implements NfcRepository {}

final class MockStorage extends Mock implements Storage {}

// ignore: avoid_implementing_value_types, for mocking
final class MockPackageInfo extends Mock implements PackageInfo {}

final class MockShopRepository extends Mock implements ShopRepository {}

final class MockNfcManager extends Mock implements NfcManager {}

final class MockBox<T> extends Mock implements Box<T> {}

final class MockAppInfoRepository extends Mock implements AppInfoRepository {}
