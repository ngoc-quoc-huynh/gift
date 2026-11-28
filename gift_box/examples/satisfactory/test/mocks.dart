import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/interfaces/native.dart';
import 'package:gift_box_satisfactory/domain/interfaces/shop.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';

final class MockAudioPlayer extends Mock implements AudioPlayer {}

final class MockLogger extends Mock implements Logger {}

final class MockLoggerRepository extends Mock implements LoggerRepository {}

final class MockNativeApi extends Mock implements NativeApi {}

final class MockNfcRepository extends Mock implements NfcRepository {}

final class MockStorage extends Mock implements Storage {}

// ignore: avoid_implementing_value_types, for mocking
final class MockPackageInfo extends Mock implements PackageInfo {}

final class MockShopApi extends Mock implements ShopApi {}

final class MockNfcManager extends Mock implements NfcManager {}
