import 'package:flutter/scheduler.dart';
import 'package:gift_box/src/ui/resources/assets.dart';
import 'package:gift_box/src/ui/resources/skin.dart';
import 'package:gift_box/src/ui/widgets/rive_player.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

/// The gift, which opens for the right key and stays closed for wrong ones.
class const GiftAnimation({
  required final Skin skin,

  /// Opens the gift when it becomes true.
  required final bool isOpen,

  /// Plays the failed attempt every time it increases.
  required final int wrongKeys,

  /// Called when the opening animation has ended.
  final VoidCallback? onOpened,
  super.key,
}) extends StatefulWidget {
  @override
  State<GiftAnimation> createState() => _GiftAnimationState();
}

// TODO: Migrate to Rive Data Binding once gift.riv defines a view model.
class _GiftAnimationState()
    extends State<GiftAnimation>
    with SingleTickerProviderStateMixin {
  /// Holds the right key until the gift is open, because the failed attempt of
  /// a wrong key releases both keys.
  late final Ticker _opening;
  BooleanInput? _isCorrect;
  BooleanInput? _isWrong;
  NumberInput? _skin;

  @override
  void initState() {
    super.initState();
    _opening = createTicker((_) => _isCorrect?.value = true);
  }

  @override
  void didUpdateWidget(GiftAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen && !oldWidget.isOpen) {
      _opening.start();
    }
    if (widget.wrongKeys > oldWidget.wrongKeys) {
      _isWrong?.value = true;
    }
  }

  @override
  void dispose() {
    _opening.dispose();
    _isCorrect?.dispose();
    _isWrong?.dispose();
    _skin?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RivePlayer(
      asset: Assets.gift,
      artboardName: 'Gift',
      onLoaded: _onLoaded,
    );
  }

  void _onLoaded(StateMachine stateMachine) {
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    _isCorrect = stateMachine.boolean('Is key correct');
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    _isWrong = stateMachine.boolean('Is key wrong');
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    _skin = stateMachine.number('Skin number')
      ?..value = widget.skin.index.toDouble();
    stateMachine.addEventListener(_onRiveEvent);
  }

  void _onRiveEvent(Event event) {
    if (event.name == 'Animation end event') {
      _opening.stop();
      widget.onOpened?.call();
    }
  }
}
