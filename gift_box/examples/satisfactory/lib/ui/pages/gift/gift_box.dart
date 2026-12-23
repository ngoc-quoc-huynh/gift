import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/gift_box/gift_box_bloc.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/config.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/snack_bar.dart';
import 'package:material_ui/material_ui.dart';

class const GiftBox({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<GiftBoxBloc>(
      create: (_) => Injector.instance<GiftBoxBloc>()
        ..add(
          const GiftBoxInitializeEvent(aid: Config.aid, pin: Config.pin),
        ),
      child: BlocListener<GiftBoxBloc, GiftBoxState>(
        listener: _onGiftBoxStateChanged,
        child: BlocBuilder<GiftBoxBloc, GiftBoxState>(
          builder: (context, state) => GiftAnimation(
            skin: Config.skin,
            isOpen: state is GiftBoxOpenOnSuccess,
            wrongKeys: switch (state) {
              GiftBoxOpenOnFailure(:final wrongKeys) => wrongKeys,
              GiftBoxIdle() ||
              GiftBoxOpenOnSuccess() ||
              GiftBoxEmulationOnFailure() => 0,
            },
            onOpened: () => context.goRoute(.sink),
          ),
        ),
      ),
    );
  }

  void _onGiftBoxStateChanged(BuildContext context, GiftBoxState state) {
    switch (state) {
      case GiftBoxIdle() || GiftBoxOpenOnSuccess() || GiftBoxOpenOnFailure():
        break;
      case GiftBoxEmulationOnFailure():
        CustomSnackBar.show(
          context,
          context.t.pages.gift.emulationStopped,
        );
    }
  }
}
