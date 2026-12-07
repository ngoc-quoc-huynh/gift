import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/gift_box/gift_box_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/assets.dart';
import 'package:gift_box_satisfactory/ui/resources/config.dart';
import 'package:gift_box_satisfactory/ui/router/app_route.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/rive_player.dart';
import 'package:gift_box_satisfactory/ui/widgets/snack_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

class GiftBox extends StatefulWidget {
  const GiftBox({super.key});

  @override
  State<GiftBox> createState() => _GiftBoxState();
}

class _GiftBoxState extends State<GiftBox> {
  BooleanInput? _isCorrect;
  BooleanInput? _isWrong;

  @override
  void dispose() {
    _isCorrect?.dispose();
    _isWrong?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GiftBoxBloc>(
      create: (_) => Injector.instance<GiftBoxBloc>()
        ..add(
          const GiftBoxInitializeEvent(aid: Config.aid, pin: Config.pin),
        ),
      child: BlocListener<GiftBoxBloc, GiftBoxState>(
        listener: _onGiftBoxStateChanged,
        child: RivePlayer(
          asset: Assets.gift,
          artboardName: 'Gift',
          onLoaded: _onInit,
        ),
      ),
    );
  }

  // TODO: Migrate to Rive Data Binding once gift.riv defines a view model.
  void _onInit(StateMachine stateMachine) {
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    _isCorrect = stateMachine.boolean('Is key correct');
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    _isWrong = stateMachine.boolean('Is key wrong');
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    stateMachine.number('Skin number')!.value = Config.skin.index.toDouble();
    stateMachine.addEventListener(_onRiveEvent);
  }

  void _onGiftBoxStateChanged(BuildContext _, GiftBoxState state) {
    switch (state) {
      case GiftBoxIdle():
        break;
      case GiftBoxOpenOnSuccess():
        _isCorrect?.value = true;
      case GiftBoxOpenOnFailure():
        _isWrong?.value = true;
      case GiftBoxEmulationOnFailure():
        CustomSnackBar.showInfo(
          context,
          context.t.pages.gift.emulationStopped,
        );
    }
  }

  void _onRiveEvent(Event event) => switch (event.name) {
    'Animation end event' =>
      context
        ..read<HydratedBoolCubit>().update(true)
        ..goRoute(AppRoute.sink),
    _ => null,
  };
}
