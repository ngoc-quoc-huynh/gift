import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

/// Plays the named artboard from a bundled Rive asset.
///
/// Shows nothing while loading or after a failure. Use a new widget key
/// when switching to a different [asset].
class const RivePlayer({
  required final String asset,
  required final String artboardName,

  /// The callback that receives the state machine when the artboard loads.
  final void Function(StateMachine stateMachine)? onLoaded,

  /// The callback when the animation fails to load.
  final VoidCallback? onFailed,
  final Alignment alignment = .center,
  final RenderResolution renderResolution = .defaultValue,
  super.key,
}) extends StatefulWidget {
  @override
  State<RivePlayer> createState() => _RivePlayerState();
}

class _RivePlayerState() extends State<RivePlayer> {
  late final _fileLoader = FileLoader.fromAsset(
    widget.asset,
    riveFactory: .rive,
  );

  @override
  void dispose() {
    _fileLoader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RiveWidgetBuilder(
      artboardSelector: .byName(widget.artboardName),
      fileLoader: _fileLoader,
      onLoaded: (state) => widget.onLoaded?.call(state.controller.stateMachine),
      onFailed: (_, _) => widget.onFailed?.call(),
      builder: (context, state) => switch (state) {
        RiveLoaded() => RiveWidget(
          controller: state.controller,
          alignment: widget.alignment,
          renderResolution: widget.renderResolution,
        ),
        RiveLoading() || RiveFailed() => const SizedBox.shrink(),
      },
    );
  }
}
