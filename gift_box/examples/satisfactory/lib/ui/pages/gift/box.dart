import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/blocs/gift_box/bloc.dart';
import 'package:gift_box_satisfactory/domain/blocs/hydrated_value/cubit.dart';
import 'package:gift_box_satisfactory/domain/repositories/haptics_repository.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/static/config.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:gift_box_satisfactory/ui/router/route.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/rive_player.dart';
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
  static final _hapticsRepository = Injector.instance<HapticsRepository>();

  @override
  void dispose() {
    _isCorrect?.dispose();
    _isWrong?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GiftBoxBloc>(
      create: (_) => GiftBoxBloc(
        aid: Config.aid,
        pin: Config.pin,
      )..add(const GiftBoxInitializeEvent()),
      child: BlocListener<GiftBoxBloc, GiftBoxState>(
        listener: _onGiftBoxStateChanged,
        child: RivePlayer(
          asset: Asset.gift(),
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
        unawaited(_hapticsRepository.vibrate());
      case GiftBoxOpenOnFailure():
        _isWrong?.value = true;
        unawaited(_hapticsRepository.vibrate());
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
