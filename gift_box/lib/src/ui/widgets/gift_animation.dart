import 'package:flutter/scheduler.dart';
import 'package:gift_box/src/ui/resources/assets.dart';
import 'package:gift_box/src/ui/resources/skin.dart';
import 'package:gift_box/src/ui/widgets/rive_player.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

/// A gift that animates successful and failed unlock attempts.
class const GiftAnimation({
  /// The color selected when the animation loads.
  required final Skin skin,

  /// Whether to open the gift as soon as the animation is ready.
  required final bool isOpen,

  /// The number of rejected keys so far.
  ///
  /// Each increase triggers one animation. Attempts during loading play
  /// once when loading finishes if the gift is still closed.
  required final int wrongKeys,

  /// The callback when the opening animation ends.
  ///
  /// If loading fails, the callback still runs once [isOpen] is `true`.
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
  bool _loadFailed = false;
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
      _open();
    } else if (widget.wrongKeys > oldWidget.wrongKeys) {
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
      onFailed: _onFailed,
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
    if (_isCorrect == null) {
      _onFailed();
    } else if (widget.isOpen) {
      _open();
    } else if (widget.wrongKeys > 0) {
      _isWrong?.value = true;
    }
  }

  void _onFailed() {
    _loadFailed = true;
    if (widget.isOpen) {
      _open();
    }
  }

  void _open() {
    if (_loadFailed) {
      // Navigation must wait until didUpdateWidget has finished.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.isOpen) {
          widget.onOpened?.call();
        }
      });
    } else if (_isCorrect != null) {
      _opening.start();
    }
  }

  void _onRiveEvent(Event event) {
    if (_opening.isActive && event.name == 'Animation end event') {
      _opening.stop();
      widget.onOpened?.call();
    }
  }
}
