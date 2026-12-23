import 'package:bloc_test/bloc_test.dart';
import 'package:gift_box/gift_box.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:rive/rive.dart';

final class MockLogger() extends Mock implements Logger;

final class MockLoggerRepository() extends Mock implements LoggerRepository;

final class MockNfcManager() extends Mock implements NfcManager;

final class MockNfcRepository() extends Mock implements NfcRepository;

final class MockCarouselImageRepository()
    extends Mock
    implements CarouselImageRepository;

final class MockLoadCarouselImagesUseCase()
    extends Mock
    implements LoadCarouselImagesUseCase;

final class MockWatchRemainingTimeUseCase()
    extends Mock
    implements WatchRemainingTimeUseCase;

final class MockCountdownCubit()
    extends MockCubit<CountdownState>
    implements CountdownCubit;

final class MockImagesCubit()
    extends MockCubit<ImagesState>
    implements ImagesCubit;

final class MockStateMachine() extends Mock implements StateMachine;

final class MockGeneralEvent() extends Mock implements GeneralEvent;
