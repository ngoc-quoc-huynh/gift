import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_basic/injector.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';

void main() {
  tearDown(Injector.instance.reset);

  test('setup resolves every cubit.', () {
    Injector.setup();

    final countdown = Injector.instance<CountdownCubit>();
    addTearDown(countdown.close);
    final images = Injector.instance<ImagesCubit>();
    addTearDown(images.close);
    final nfcStatus = Injector.instance<NfcStatusCubit>();
    addTearDown(nfcStatus.close);
    final giftBox = Injector.instance<GiftBoxCubit>();
    addTearDown(giftBox.close);

    expect(countdown.state, const CountdownLoadInProgress());
    expect(images.state, const ImagesLoadInProgress());
    expect(nfcStatus.state, const NfcStatusLoadInProgress());
    expect(giftBox.state, const GiftBoxWaiting());
  });
}
