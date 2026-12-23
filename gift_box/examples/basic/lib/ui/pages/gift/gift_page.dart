import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box/ui.dart';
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
        body: SafeArea(
          child: BlocBuilder<GiftBoxCubit, GiftBoxState>(
            builder: (context, state) => Column(
              children: [
                Expanded(
                  child: GiftConfetti(
                    child: GiftAnimation(
                      skin: Config.skin,
                      isOpen: state is GiftBoxOpened,
                      wrongKeys: switch (state) {
                        GiftBoxWrongKey(:final count) => count,
                        GiftBoxWaiting() ||
                        GiftBoxOpened() ||
                        GiftBoxEmulationOnFailure() => 0,
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const .all(24),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      switch (state) {
                        GiftBoxWaiting() => 'Hold your key to the phone.',
                        GiftBoxOpened() => 'Your gift is open!',
                        GiftBoxWrongKey() => 'Wrong key, try again.',
                        GiftBoxEmulationOnFailure() =>
                          'NFC stopped. Restart the app to try again.',
                      },
                      textAlign: .center,
                      style: TextTheme.of(context).headlineSmall,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
