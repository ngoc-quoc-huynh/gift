import 'dart:async';

import 'package:gift_box/src/ui/resources/assets.dart';
import 'package:gift_box/src/ui/resources/skin.dart';
import 'package:gift_box/src/ui/widgets/rive_player.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

/// A gift that animates successful and failed unlock attempts.
///
/// If the animation can't be loaded, [onKeyStuck] and [onOpened] still run.
class const GiftAnimation({
  /// The color selected when the animation loads.
  required final Skin skin,

  /// Whether to open the gift as soon as the animation is ready.
  required final bool isOpen,

  /// The number of rejected keys so far.
  required final int wrongKeys,

  /// Called when the gift has loaded and can be shown.
  required final VoidCallback onLoaded,

  /// Called when a wrong key gets stuck in the lock.
  ///
  /// Wrong keys that are read while one is on its way share its attempt.
  required final VoidCallback onKeyStuck,

  /// Called when the lid is up.
  required final VoidCallback onOpened,
  super.key,
}) extends StatefulWidget {
  @override
  State<GiftAnimation> createState() => _GiftAnimationState();
}

// TODO: Migrate to Rive Data Binding once gift.riv defines a view model.
class _GiftAnimationState() extends State<GiftAnimation> {
  /// The size of the artboard in the file.
  static const _artboard = Size(412, 319);

  bool _hasOpened = false;
  bool _holdsWrongKey = false;
  bool _isKeyStuck = false;
  bool _loadFailed = false;
  BooleanInput? _isLockFalling;
  BooleanInput? _isCorrect;
  BooleanInput? _isWrong;
  NumberInput? _skin;

  @override
  void didUpdateWidget(GiftAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isOpening = widget.isOpen && !oldWidget.isOpen;
    final isWrong = widget.wrongKeys > oldWidget.wrongKeys;
    if (!isOpening && !isWrong) {
      return;
    }
    if (isWrong) {
      _holdsWrongKey = true;
    }
    if (_loadFailed) {
      _reportWithoutRive(isOpening: isOpening);
    } else {
      _applyKeys();
    }
  }

  @override
  void dispose() {
    _isLockFalling?.dispose();
    _isCorrect?.dispose();
    _isWrong?.dispose();
    _skin?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A tap would shake the lock and hold up the next key.
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight;
          final width = height * _artboard.aspectRatio;
          return OverflowBox(
            alignment: .bottomCenter,
            minWidth: width,
            maxWidth: width,
            // The open lid rises above the artboard.
            minHeight: 1.05 * height,
            maxHeight: 1.05 * height,
            child: RivePlayer(
              asset: Assets.gift,
              artboardName: 'Gift',
              onLoaded: _onLoaded,
              onFailed: _onFailed,
              alignment: .bottomCenter,
              // Keeps the gift sharp and smooth while it grows.
              renderResolution: const .layout(),
            ),
          );
        },
      ),
    );
  }

  void _onLoaded(StateMachine stateMachine) {
    // ignore: deprecated_member_use, until gift.riv supports Data Binding.
    _isLockFalling = stateMachine.boolean('Is lock falling');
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
      return;
    }
    _isLockFalling?.value = true;
    _applyKeys();
    widget.onLoaded();
  }

  void _onFailed() {
    _loadFailed = true;
    _reportWithoutRive(isOpening: widget.isOpen);
  }

  void _reportWithoutRive({required bool isOpening}) {
    // The callbacks can rebuild or leave the page, so they must wait until
    // didUpdateWidget has finished.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _holdsWrongKey) {
        _holdsWrongKey = false;
        widget.onKeyStuck();
      }
      if (mounted && isOpening) {
        widget.onOpened();
      }
    });
  }

  void _applyKeys() {
    if (!mounted || _hasOpened) {
      return;
    }
    if (_holdsWrongKey) {
      _isWrong?.value = true;
    }
    if (widget.isOpen) {
      _isCorrect?.value = true;
    }
  }

  void _onRiveEvent(Event event) {
    switch (event.name) {
      case 'Fall lock event':
        // Rive resets the lock immediately after delivering this event.
        scheduleMicrotask(() {
          if (mounted) {
            _isLockFalling?.value = true;
          }
        });
      case 'Key wrong event':
        // Both keys fire this event. A wrong key also fires it on the way out.
        if (_isKeyStuck) {
          _isKeyStuck = false;
        } else if (_holdsWrongKey) {
          _holdsWrongKey = false;
          _isKeyStuck = true;
          widget.onKeyStuck();
        }
        // The file resets both inputs after dispatching the key events.
        scheduleMicrotask(_applyKeys);
      case 'Animation end event' when widget.isOpen && !_hasOpened:
        _hasOpened = true;
        widget.onOpened();
    }
  }
}
