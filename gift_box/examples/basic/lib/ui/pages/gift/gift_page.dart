import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_basic/injector.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';
import 'package:gift_box_basic/ui/resources/config.dart';
import 'package:material_ui/material_ui.dart';

class const GiftPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<GiftBoxCubit>(
      create: (_) =>
          Injector.instance<GiftBoxCubit>()
            ..start(aid: Config.aid, pin: Config.pin).unawaited(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gift Box'),
        ),
        body: Center(
          child: BlocBuilder<GiftBoxCubit, GiftBoxState>(
            builder: (context, state) => Text(switch (state) {
              GiftBoxWaiting() => 'Hold your key to the phone.',
              GiftBoxOpened() => 'Your gift is open!',
              GiftBoxWrongKey() => 'Wrong key, try again.',
              GiftBoxEmulationOnFailure() =>
                'NFC stopped. Restart the app to try again.',
            }),
          ),
        ),
      ),
    );
  }
}
