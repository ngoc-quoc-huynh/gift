/// @docImport 'package:gift_box/src/ui/widgets/countdown/photo_countdown.dart';
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/src/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:gift_box/src/ui/resources/skin.dart';
import 'package:gift_box/src/ui/utils/countdown_colors.dart';
import 'package:gift_box/src/ui/widgets/gift/gift_animation.dart';
import 'package:gift_box/src/ui/widgets/gift/gift_backdrop.dart';
import 'package:gift_box/src/ui/widgets/gift/gift_labels.dart';
import 'package:material_ui/material_ui.dart';

/// A gift in front of the photo that was chosen in the countdown.
///
/// Provide an [NfcStatusCubit] above this widget and call
/// [NfcStatusCubit.check] to start it. While NFC is off, a button offers to
/// turn it on.
class const PhotoGift({
  /// The asset path from [PhotoCountdown.onPressed], or null for a plain
  /// background.
  required final String? photo,
  required final Skin skin,
  required final bool isOpen,

  /// The number of rejected keys so far.
  required final int wrongKeys,

  /// Whether NFC has stopped after too many wrong keys.
  required final bool isStopped,
  required final GiftLabels labels,

  /// Called one second after the lid is up.
  final VoidCallback? onOpened,
  super.key,
}) extends StatefulWidget {
  @override
  State<PhotoGift> createState() => _PhotoGiftState();
}

class _PhotoGiftState() extends State<PhotoGift> {
  late final AppLifecycleListener _lifecycle;
  bool _isWrongKeyComing = false;
  bool _isLoaded = false;
  bool _isLidUp = false;
  Timer? _leaving;

  /// The text below the gift. The first rule that fits wins.
  String? get _text => switch (widget) {
    PhotoGift(isOpen: true, :final labels) =>
      _isLidUp && !_isLoaded ? labels.opened : null,
    PhotoGift(isStopped: true, :final labels) => labels.stopped,
    _ when _isWrongKeyComing => null,
    PhotoGift(wrongKeys: > 0, :final labels) => labels.wrongKey,
    PhotoGift(:final labels) => labels.holdKey,
  };

  @override
  void initState() {
    super.initState();
    // NFC can be switched in the quick settings, too.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(context.read<NfcStatusCubit>().check()),
    );
  }

  @override
  void didUpdateWidget(PhotoGift oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isWrongKeyRead = widget.wrongKeys > oldWidget.wrongKeys;
    final isRightKeyRead = widget.isOpen && !oldWidget.isOpen;
    if (isWrongKeyRead) {
      _isWrongKeyComing = true;
    }
    if (isWrongKeyRead || isRightKeyRead) {
      unawaited(HapticFeedback.vibrate());
    }
    if (widget.isStopped && !oldWidget.isStopped) {
      unawaited(HapticFeedback.errorNotification());
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _leaving?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GiftBackdrop(
    photo: widget.photo,
    builder: (context, colors) => _GiftLayout(
      shade: colors.background,
      isGrown: _isLoaded,
      gift: GiftAnimation(
        skin: widget.skin,
        isOpen: widget.isOpen,
        wrongKeys: widget.wrongKeys,
        onLoaded: () => setState(() => _isLoaded = true),
        onKeyStuck: _onKeyStuck,
        onOpened: _onLidUp,
      ),
      text: Semantics(
        container: true,
        liveRegion: true,
        label: _isLidUp ? widget.labels.opened : _text,
        child: _GiftTexts(
          widget.labels,
          visible: _text,
          button: _NfcButton(
            widget.labels,
            colors: colors,
            isWaiting: !widget.isOpen && !widget.isStopped,
          ),
        ),
      ),
    ),
  );

  void _onKeyStuck() {
    if (widget.isOpen || widget.isStopped) {
      return;
    }
    setState(() => _isWrongKeyComing = false);
    unawaited(HapticFeedback.errorNotification());
  }

  void _onLidUp() {
    setState(() => _isLidUp = true);
    unawaited(HapticFeedback.successNotification());
    _leaving = Timer(
      const Duration(seconds: 1),
      () => widget.onOpened?.call(),
    );
  }
}

/// Stands the [gift] above the [text], which starts where the countdown had its
/// button.
class const _GiftLayout({
  required final Color shade,
  required final bool isGrown,
  required final Widget gift,
  required final Widget text,
}) extends StatelessWidget {
  // Cubic approximation of the Material 3 expressive slow spatial spring.
  // https://m3.material.io/styles/motion/overview/specs#e3e4f10b-6314-47b7-9051-988066081fa0
  static const _expressiveSlowSpatial = Cubic(0.39, 1.29, 0.35, 0.98);

  @override
  Widget build(BuildContext context) {
    final safeArea = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final screen = constraints.biggest;
        return Column(
          crossAxisAlignment: .stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final base = constraints.maxHeight;
                  final height = math
                      .min(
                        1.1 * screen.width,
                        base - safeArea.top,
                      )
                      .clamp(1.0, 640.0);
                  // The middle of the button in the countdown.
                  final origin = screen.height - safeArea.bottom - 72;
                  return Stack(
                    clipBehavior: .none,
                    children: [
                      // Also lies behind the text.
                      Positioned(
                        left: 0,
                        top: 0,
                        right: 0,
                        height: screen.height,
                        child: _Shade(color: shade, base: base / screen.height),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: height,
                        child: ExcludeSemantics(
                          child: AnimatedScale(
                            scale: isGrown ? 1 : 0.1,
                            alignment: Alignment(
                              0,
                              1 + 2 * (origin - base) / height,
                            ),
                            duration: const Duration(milliseconds: 650),
                            curve: _expressiveSlowSpatial,
                            child: gift,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 40),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: (screen.height - safeArea.vertical) * 0.6,
              ),
              child: text,
            ),
            SizedBox(height: 24 + safeArea.bottom),
          ],
        );
      },
    );
  }
}

/// Darkens the photo towards the [base] of the gift and below.
class const _Shade({
  required final Color color,

  /// As a fraction of the height.
  required final double base,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(
      begin: color.withValues(alpha: 0),
      end: color.withValues(alpha: 0.64),
    ),
    duration: Durations.extralong1,
    curve: Easing.emphasizedDecelerate,
    builder: (context, color, _) => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: .topCenter,
          end: .bottomCenter,
          colors: [color!.withValues(alpha: 0), color],
          stops: [math.min(0.25, base), base],
        ),
      ),
    ),
  );
}

/// Lays out all texts and the [button], so that the gift stays in place when
/// one of them comes or goes.
class const _GiftTexts(
  final GiftLabels labels, {
  required final String? visible,
  required final Widget button,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(begin: 0, end: 1),
    // Gives the growing gift a head start.
    duration: const Duration(milliseconds: 675),
    curve: const Interval(325 / 675, 1),
    builder: (context, opacity, child) => Opacity(
      opacity: opacity,
      child: child,
    ),
    child: Padding(
      padding: const .symmetric(horizontal: 24),
      child: Stack(
        alignment: .topCenter,
        children: [
          // On top, it would take the taps of the button.
          for (final text in [labels.stopped, labels.opened])
            _FadingText(text, isVisible: text == visible),
          Column(
            mainAxisSize: .min,
            spacing: 12,
            children: [
              Flexible(
                child: Stack(
                  alignment: .topCenter,
                  children: [
                    for (final text in [labels.holdKey, labels.wrongKey])
                      _FadingText(text, isVisible: text == visible),
                  ],
                ),
              ),
              button,
            ],
          ),
        ],
      ),
    ),
  );
}

class const _FadingText(
  final String text, {
  required final bool isVisible,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _Fading(
    isVisible: isVisible,
    // The live region around all texts has the label.
    child: ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) => FittedBox(
          fit: .scaleDown,
          child: SizedBox(
            width: constraints.maxWidth,
            child: Text(
              text,
              style: TextTheme.of(context).headlineSmall
                  ?.copyWith(color: Colors.white),
              textAlign: .center,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Offers to turn on NFC while it is off.
class const _NfcButton(
  final GiftLabels labels, {
  required final CountdownColors colors,

  /// Whether a key can still open the gift.
  required final bool isWaiting,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      BlocConsumer<NfcStatusCubit, NfcStatusState>(
        listener: (context, state) {
          if (isWaiting && state is NfcSettingsOpenOnFailure) {
            ScaffoldMessenger.of(context)
              ..removeCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(labels.nfcSettingsFailed)));
          }
        },
        builder: (context, state) {
          final isOff = switch (state) {
            NfcStatusLoadOnSuccess(:final isEnabled) => !isEnabled,
            NfcSettingsOpenOnFailure() => true,
            NfcStatusLoadInProgress() || NfcStatusLoadOnFailure() => false,
          };
          final isVisible = isWaiting && isOff;
          return _Fading(
            isVisible: isVisible,
            child: FilledButtonTheme(
              data: const FilledButtonThemeData(variant: .material3Expressive),
              child: FilledButton.icon(
                // Without a callback, the hidden button takes no taps or focus.
                onPressed: isVisible
                    ? () => unawaited(
                        context.read<NfcStatusCubit>().openSettings(),
                      )
                    : null,
                style: colors.buttonStyle,
                icon: const Icon(Icons.nfc),
                label: Semantics(
                  liveRegion: true,
                  child: Text(labels.turnOnNfc),
                ),
              ),
            ),
          );
        },
      );
}

/// Comes and goes like the content of the countdown.
class const _Fading({
  required final bool isVisible,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: isVisible ? 1 : 0,
    duration: isVisible ? Durations.medium3 : Durations.short3,
    curve: isVisible ? const Interval(0.4, 1) : Curves.linear,
    child: child,
  );
}
