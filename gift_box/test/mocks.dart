import 'package:gift_box/gift_box.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nfc_manager/nfc_manager.dart';

final class MockLogger extends Mock implements Logger {}

final class MockLoggerRepository extends Mock implements LoggerRepository {}

final class MockNfcManager extends Mock implements NfcManager {}
