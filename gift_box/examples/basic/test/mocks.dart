import 'package:bloc_test/bloc_test.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';
import 'package:mocktail/mocktail.dart';

final class MockStartEmulationUseCase()
    extends Mock
    implements StartEmulationUseCase;

final class MockCountdownCubit()
    extends MockCubit<CountdownState>
    implements CountdownCubit;

final class MockImagesCubit()
    extends MockCubit<ImagesState>
    implements ImagesCubit;

final class MockNfcStatusCubit()
    extends MockCubit<NfcStatusState>
    implements NfcStatusCubit;

final class MockGiftBoxCubit()
    extends MockCubit<GiftBoxState>
    implements GiftBoxCubit;
