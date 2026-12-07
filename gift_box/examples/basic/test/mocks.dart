import 'package:bloc_test/bloc_test.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_basic/domain/use_cases/start_emulation_use_case.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';
import 'package:mocktail/mocktail.dart';

final class MockNfcRepository() extends Mock implements NfcRepository;

final class MockStartEmulationUseCase()
    extends Mock
    implements StartEmulationUseCase;

final class MockGiftBoxCubit()
    extends MockCubit<GiftBoxState>
    implements GiftBoxCubit;
