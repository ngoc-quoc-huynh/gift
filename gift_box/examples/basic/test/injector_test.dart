import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_basic/injector.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';

void main() {
  tearDown(Injector.instance.reset);

  test('setup resolves the gift box cubit.', () {
    Injector.setup();

    final cubit = Injector.instance<GiftBoxCubit>();
    addTearDown(cubit.close);
    expect(cubit.state, const GiftBoxWaiting());
  });
}
